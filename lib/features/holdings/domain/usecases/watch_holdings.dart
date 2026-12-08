import '../entities/holding.dart';
import '../repositories/holdings_repository.dart';

class WatchHoldings {
  const WatchHoldings(this._repo);
  final HoldingsRepository _repo;
  Stream<List<Holding>> call() => _repo.watch();
}
