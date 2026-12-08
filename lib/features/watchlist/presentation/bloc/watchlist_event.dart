part of 'watchlist_bloc.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();
  @override
  List<Object?> get props => const [];
}

class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted();
}

class WatchlistCreated extends WatchlistEvent {
  const WatchlistCreated(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

class WatchlistRenamed extends WatchlistEvent {
  const WatchlistRenamed(this.id, this.name);
  final String id;
  final String name;
  @override
  List<Object?> get props => [id, name];
}

class WatchlistDeleted extends WatchlistEvent {
  const WatchlistDeleted(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class WatchlistSelected extends WatchlistEvent {
  const WatchlistSelected(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class SymbolsAdded extends WatchlistEvent {
  const SymbolsAdded(this.id, this.symbols);
  final String id;
  final List<String> symbols;
  @override
  List<Object?> get props => [id, symbols];
}

class SymbolRemoved extends WatchlistEvent {
  const SymbolRemoved(this.id, this.symbol);
  final String id;
  final String symbol;
  @override
  List<Object?> get props => [id, symbol];
}

class SymbolsReordered extends WatchlistEvent {
  const SymbolsReordered(this.id, this.oldIndex, this.newIndex);
  final String id;
  final int oldIndex;
  final int newIndex;
  @override
  List<Object?> get props => [id, oldIndex, newIndex];
}
