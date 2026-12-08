// Adapts the mock feed to the domain MarketRepository contract.
import '../../../../core/error/failures.dart';
import '../../domain/entities/quote.dart';
import '../../domain/entities/stock.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/mock_market_feed.dart';
import '../datasources/stock_catalog.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(this._feed);

  final MockMarketFeed _feed;

  @override
  List<Stock> get stocks => StockCatalog.stocks;

  @override
  Stock stockOf(String symbol) =>
      StockCatalog.bySymbol(symbol) ??
      (throw MarketDataFailure('Unknown symbol: $symbol'));

  @override
  Quote quoteOf(String symbol) =>
      _feed.latest(symbol) ??
      (throw MarketDataFailure('No price available for $symbol'));

  @override
  Stream<Quote> watchQuote(String symbol) =>
      _feed.watch(symbol) ??
      (throw MarketDataFailure('Unknown symbol: $symbol'));

  @override
  Map<String, Quote> get snapshot => _feed.snapshot;

  @override
  Stream<Map<String, Quote>> get snapshots => _feed.snapshots;

  @override
  double get ticksPerSecondPerStock => _feed.ticksPerSecondPerStock;

  @override
  void setTickRate(double rate) => _feed.setTickRate(rate);

  @override
  void startFeed() => _feed.start();

  @override
  void stopFeed() => _feed.stop();
}
