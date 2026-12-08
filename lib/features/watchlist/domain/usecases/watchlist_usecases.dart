// One small class per user intent; each simply delegates to the repository.
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

class LoadWatchlists {
  const LoadWatchlists(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call() => _repo.load();
}

class CreateWatchlist {
  const CreateWatchlist(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String name) => _repo.create(name);
}

class RenameWatchlist {
  const RenameWatchlist(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String id, String name) => _repo.rename(id, name);
}

class DeleteWatchlist {
  const DeleteWatchlist(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String id) => _repo.delete(id);
}

class AddSymbols {
  const AddSymbols(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String id, List<String> symbols) =>
      _repo.addSymbols(id, symbols);
}

class RemoveSymbol {
  const RemoveSymbol(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String id, String symbol) =>
      _repo.removeSymbol(id, symbol);
}

class ReorderSymbols {
  const ReorderSymbols(this._repo);
  final WatchlistRepository _repo;
  Future<List<Watchlist>> call(String id, int oldIndex, int newIndex) =>
      _repo.reorder(id, oldIndex, newIndex);
}
