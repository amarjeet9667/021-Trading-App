// Mock exchange: a random-walk tick generator.
//
// Design notes:
//  * One broadcast stream PER symbol -> a tick only wakes its own listeners.
//  * A fixed 50ms timer emits `rate * stocks * dt` ticks (fractional carry),
//    so high stress rates never need a tiny timer period.
//  * Whole-market snapshots are throttled so aggregate screens stay cheap.
import 'dart:async';
import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/quote.dart';
import '../../domain/entities/stock.dart';

class MockMarketFeed {
  MockMarketFeed({
    required List<Stock> stocks,
    required double ticksPerSecondPerStock,
    Random? random,
  })  : _random = random ?? Random(),
        _rate = ticksPerSecondPerStock {
    for (final s in stocks) {
      _quotes[s.symbol] = Quote(
        symbol: s.symbol,
        ltp: s.basePrice,
        prevClose: s.basePrice,
        direction: TickDirection.flat,
        seq: 0,
      );
      _controllers[s.symbol] = StreamController<Quote>.broadcast();
    }
    _symbols = _quotes.keys.toList(growable: false);
  }

  final Random _random;
  final Map<String, Quote> _quotes = {};
  final Map<String, StreamController<Quote>> _controllers = {};
  final StreamController<Map<String, Quote>> _snapshotController =
      StreamController<Map<String, Quote>>.broadcast();
  late final List<String> _symbols;

  Timer? _tickTimer;
  Timer? _snapshotTimer;
  double _rate;
  double _pendingTicks = 0;
  bool _dirty = false;
  int _seq = 0;

  double get ticksPerSecondPerStock => _rate;
  Map<String, Quote> get snapshot => Map.unmodifiable(_quotes);
  Stream<Map<String, Quote>> get snapshots => _snapshotController.stream;

  Quote? latest(String symbol) => _quotes[symbol];

  Stream<Quote>? watch(String symbol) => _controllers[symbol]?.stream;

  void setTickRate(double rate) {
    _rate = rate.clamp(0.1, AppConstants.maxTicksPerSecondPerStock).toDouble();
  }

  void start() {
    if (_tickTimer != null) return;
    _tickTimer =
        Timer.periodic(AppConstants.feedTickInterval, (_) => _onTimer());
    _snapshotTimer = Timer.periodic(AppConstants.uiSnapshotInterval, (_) {
      if (!_dirty) return;
      _dirty = false;
      _snapshotController.add(snapshot);
    });
  }

  void stop() {
    _tickTimer?.cancel();
    _snapshotTimer?.cancel();
    _tickTimer = null;
    _snapshotTimer = null;
  }

  void dispose() {
    stop();
    for (final c in _controllers.values) {
      c.close();
    }
    _snapshotController.close();
  }

  void _onTimer() {
    final dt = AppConstants.feedTickInterval.inMilliseconds / 1000;
    _pendingTicks += _rate * _symbols.length * dt;
    final count = _pendingTicks.floor();
    _pendingTicks -= count;
    for (var i = 0; i < count; i++) {
      _emitTick(_symbols[_random.nextInt(_symbols.length)]);
    }
  }

  void _emitTick(String symbol) {
    final current = _quotes[symbol]!;

    // Random move of 1..N ticks, up or down.
    var steps = _random.nextInt(AppConstants.maxTickSteps) + 1;
    if (_random.nextBool()) steps = -steps;

    // Keep price inside the daily circuit band around previous close.
    final band =
        current.prevClose.paise * AppConstants.circuitLimitPercent ~/ 100;
    final next = (current.ltp.paise + steps * AppConstants.tickSizePaise)
        .clamp(current.prevClose.paise - band, current.prevClose.paise + band)
        .toInt();
    if (next == current.ltp.paise) return;

    final quote = Quote(
      symbol: symbol,
      ltp: Money(next),
      prevClose: current.prevClose,
      direction: next > current.ltp.paise ? TickDirection.up : TickDirection.down,
      seq: ++_seq,
    );
    _quotes[symbol] = quote;
    _dirty = true;
    _controllers[symbol]!.add(quote);
  }
}
