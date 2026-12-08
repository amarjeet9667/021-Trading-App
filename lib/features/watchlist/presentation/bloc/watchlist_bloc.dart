// Manages all watchlists and which one is selected.
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/usecases/watchlist_usecases.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({
    required LoadWatchlists loadWatchlists,
    required CreateWatchlist createWatchlist,
    required RenameWatchlist renameWatchlist,
    required DeleteWatchlist deleteWatchlist,
    required AddSymbols addSymbols,
    required RemoveSymbol removeSymbol,
    required ReorderSymbols reorderSymbols,
  })  : _load = loadWatchlists,
        _create = createWatchlist,
        _rename = renameWatchlist,
        _delete = deleteWatchlist,
        _add = addSymbols,
        _remove = removeSymbol,
        _reorder = reorderSymbols,
        super(const WatchlistState()) {
    on<WatchlistStarted>((e, emit) => _apply(emit, _load.call));
    on<WatchlistCreated>((e, emit) async {
      await _apply(emit, () => _create(e.name), selectNewest: true);
    });
    on<WatchlistRenamed>((e, emit) => _apply(emit, () => _rename(e.id, e.name)));
    on<WatchlistDeleted>((e, emit) => _apply(emit, () => _delete(e.id)));
    on<WatchlistSelected>((e, emit) => emit(state.copyWith(selectedId: e.id)));
    on<SymbolsAdded>((e, emit) => _apply(emit, () => _add(e.id, e.symbols)));
    on<SymbolRemoved>((e, emit) => _apply(emit, () => _remove(e.id, e.symbol)));
    on<SymbolsReordered>(_onReordered);
  }

  final LoadWatchlists _load;
  final CreateWatchlist _create;
  final RenameWatchlist _rename;
  final DeleteWatchlist _delete;
  final AddSymbols _add;
  final RemoveSymbol _remove;
  final ReorderSymbols _reorder;

  /// Runs a repository action and emits the result (or an error message).
  Future<void> _apply(
    Emitter<WatchlistState> emit,
    Future<List<Watchlist>> Function() action, {
    bool selectNewest = false,
  }) async {
    try {
      final list = await action();
      emit(state.copyWith(
        status: WatchlistStatus.ready,
        watchlists: list,
        selectedId: selectNewest && list.isNotEmpty ? list.last.id : null,
      ));
    } on Failure catch (f) {
      _notify(emit, f.message);
    } catch (_) {
      _notify(emit, 'Something went wrong. Please try again.');
    }
  }

  // Reorder is optimistic so the dragged row never "snaps back" while saving.
  Future<void> _onReordered(
      SymbolsReordered e, Emitter<WatchlistState> emit) async {
    final previous = state;
    emit(state.copyWith(
      watchlists: [
        for (final w in state.watchlists)
          w.id == e.id ? w.moveSymbol(e.oldIndex, e.newIndex) : w,
      ],
    ));
    try {
      emit(state.copyWith(
          watchlists: await _reorder(e.id, e.oldIndex, e.newIndex)));
    } on Failure catch (f) {
      emit(previous);
      _notify(emit, f.message);
    }
  }

  // Emit-then-clear so the same message can be shown twice in a row.
  void _notify(Emitter<WatchlistState> emit, String message) {
    emit(state.copyWith(status: WatchlistStatus.ready, message: message));
    emit(state.copyWith(clearMessage: true));
  }
}
