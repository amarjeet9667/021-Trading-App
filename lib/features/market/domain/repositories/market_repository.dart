// Contract for the single source of price data.
import '../entities/quote.dart';
import '../entities/stock.dart';

abstract class MarketRepository {
  List<Stock> get stocks;
  Stock stockOf(String symbol);

  /// Latest known quote (always current, never stale).
  Quote quoteOf(String symbol);

  /// Per-symbol tick stream: only listeners of that symbol are notified.
  Stream<Quote> watchQuote(String symbol);

  /// Latest quote of every stock.
  Map<String, Quote> get snapshot;

  /// Throttled whole-market snapshots (for aggregate screens like Holdings).
  Stream<Map<String, Quote>> get snapshots;

  double get ticksPerSecondPerStock;
  void setTickRate(double ticksPerSecondPerStock);

  void startFeed();
  void stopFeed();
}
