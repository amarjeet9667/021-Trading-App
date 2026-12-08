// Every mutation returns the full, updated list of watchlists.
import '../entities/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<Watchlist>> load();
  Future<List<Watchlist>> create(String name);
  Future<List<Watchlist>> rename(String id, String name);
  Future<List<Watchlist>> delete(String id);
  Future<List<Watchlist>> addSymbols(String id, List<String> symbols);
  Future<List<Watchlist>> removeSymbol(String id, String symbol);
  Future<List<Watchlist>> reorder(String id, int oldIndex, int newIndex);
}
