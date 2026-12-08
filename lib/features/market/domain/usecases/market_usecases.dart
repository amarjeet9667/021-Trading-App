// Small single-purpose use cases wrapping the market repository.
import '../entities/quote.dart';
import '../entities/stock.dart';
import '../repositories/market_repository.dart';

class GetStocks {
  const GetStocks(this._repo);
  final MarketRepository _repo;
  List<Stock> call() => _repo.stocks;
}

class GetStock {
  const GetStock(this._repo);
  final MarketRepository _repo;
  Stock call(String symbol) => _repo.stockOf(symbol);
}

class GetQuote {
  const GetQuote(this._repo);
  final MarketRepository _repo;
  Quote call(String symbol) => _repo.quoteOf(symbol);
}

class WatchQuote {
  const WatchQuote(this._repo);
  final MarketRepository _repo;
  Stream<Quote> call(String symbol) => _repo.watchQuote(symbol);
}

class GetSnapshot {
  const GetSnapshot(this._repo);
  final MarketRepository _repo;
  Map<String, Quote> call() => _repo.snapshot;
}

class WatchSnapshots {
  const WatchSnapshots(this._repo);
  final MarketRepository _repo;
  Stream<Map<String, Quote>> call() => _repo.snapshots;
}

class SetTickRate {
  const SetTickRate(this._repo);
  final MarketRepository _repo;
  void call(double rate) => _repo.setTickRate(rate);
}
