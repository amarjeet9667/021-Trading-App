// In-memory copy of watchlists, persisted to local storage as JSON.
import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../models/watchlist_mapper.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl({
    required KeyValueStore store,
    required Set<String> allowedSymbols,
  })  : _store = store,
        _allowed = allowedSymbols;

  final KeyValueStore _store;
  final Set<String> _allowed;
  List<Watchlist> _items = const [];

  @override
  Future<List<Watchlist>> load() async {
    final raw = _store.read(StorageKeys.watchlists);
    if (raw == null) return _commit([_seed()]);
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _items = decoded
          .map((e) => WatchlistMapper.fromJson(e as Map<String, dynamic>))
          .map(_sanitize)
          .toList(growable: false);
    } catch (_) {
      // Corrupt data: start clean rather than crash.
      return _commit([_seed()]);
    }
    return _items;
  }

  @override
  Future<List<Watchlist>> create(String name) {
    if (_items.length >= AppConstants.maxWatchlists) {
      throw const ValidationFailure(
          'You can have up to ${AppConstants.maxWatchlists} watchlists');
    }
    final clean = _validName(name, exceptId: null);
    return _commit([..._items, Watchlist(id: _newId(), name: clean, symbols: const [])]);
  }

  @override
  Future<List<Watchlist>> rename(String id, String name) {
    final clean = _validName(name, exceptId: id);
    return _commit(_map(id, (w) => w.copyWith(name: clean)));
  }

  @override
  Future<List<Watchlist>> delete(String id) =>
      _commit(_items.where((w) => w.id != id).toList());

  @override
  Future<List<Watchlist>> addSymbols(String id, List<String> symbols) {
    return _commit(_map(id, (w) {
      final merged = [...w.symbols];
      for (final s in symbols) {
        if (_allowed.contains(s) && !merged.contains(s)) merged.add(s);
      }
      return w.copyWith(symbols: merged);
    }));
  }

  @override
  Future<List<Watchlist>> removeSymbol(String id, String symbol) {
    return _commit(_map(
      id,
      (w) => w.copyWith(symbols: w.symbols.where((s) => s != symbol).toList()),
    ));
  }

  @override
  Future<List<Watchlist>> reorder(String id, int oldIndex, int newIndex) =>
      _commit(_map(id, (w) => w.moveSymbol(oldIndex, newIndex)));

  // ---- helpers ----

  List<Watchlist> _map(String id, Watchlist Function(Watchlist) update) =>
      _items.map((w) => w.id == id ? update(w) : w).toList();

  /// Persists first; memory only changes if the write succeeds.
  Future<List<Watchlist>> _commit(List<Watchlist> next) async {
    try {
      await _store.write(
        StorageKeys.watchlists,
        jsonEncode(next.map(WatchlistMapper.toJson).toList()),
      );
    } catch (_) {
      throw const StorageFailure('Could not save your watchlists');
    }
    _items = List.unmodifiable(next);
    return _items;
  }

  String _validName(String raw, {required String? exceptId}) {
    final name = raw.trim();
    if (name.isEmpty) throw const ValidationFailure('Name cannot be empty');
    if (name.length > AppConstants.maxWatchlistNameLength) {
      throw const ValidationFailure(
          'Name must be at most ${AppConstants.maxWatchlistNameLength} characters');
    }
    final duplicate = _items.any(
      (w) => w.id != exceptId && w.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      throw const ValidationFailure('A watchlist with this name already exists');
    }
    return name;
  }

  // Drops unknown/duplicate symbols from stored data.
  Watchlist _sanitize(Watchlist w) => w.copyWith(
        symbols: w.symbols.where(_allowed.contains).toSet().toList(),
      );

  Watchlist _seed() => Watchlist(
        id: _newId(),
        name: AppConstants.defaultWatchlistName,
        symbols: const ['RELIANCE', 'TCS', 'INFY'],
      );

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
