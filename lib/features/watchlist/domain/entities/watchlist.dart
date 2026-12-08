// A named, ordered list of stock symbols.
import 'package:equatable/equatable.dart';

class Watchlist extends Equatable {
  const Watchlist({required this.id, required this.name, required this.symbols});

  final String id;
  final String name;
  final List<String> symbols;

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
        id: id,
        name: name ?? this.name,
        symbols: symbols ?? this.symbols,
      );

  /// Moves a symbol using ReorderableListView index semantics.
  Watchlist moveSymbol(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= symbols.length) return this;
    final list = [...symbols];
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    target = target.clamp(0, list.length - 1).toInt();
    list.insert(target, list.removeAt(oldIndex));
    return copyWith(symbols: list);
  }

  @override
  List<Object?> get props => [id, name, symbols];
}
