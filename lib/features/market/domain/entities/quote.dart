// A single immutable price snapshot emitted by the feed.
import 'package:equatable/equatable.dart';

import '../../../../core/utils/money.dart';

enum TickDirection { up, down, flat }

class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.prevClose,
    required this.direction,
    required this.seq,
  });

  final String symbol;
  final Money ltp;
  final Money prevClose;

  /// Direction of the last tick (drives the green/red flash).
  final TickDirection direction;

  /// Monotonic counter so UI can detect "a new tick" reliably.
  final int seq;

  Money get change => ltp - prevClose;
  double get changePercent => change.percentOf(prevClose);

  @override
  List<Object?> get props => [symbol, ltp, prevClose, direction, seq];
}
