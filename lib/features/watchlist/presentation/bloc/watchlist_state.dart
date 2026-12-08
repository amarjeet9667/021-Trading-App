part of 'watchlist_bloc.dart';

enum WatchlistStatus { loading, ready }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.loading,
    this.watchlists = const [],
    this.selectedId,
    this.message,
  });

  final WatchlistStatus status;
  final List<Watchlist> watchlists;
  final String? selectedId;

  /// One-shot error text shown as a snackbar.
  final String? message;

  /// Selected watchlist; falls back to the first one (e.g. after delete).
  Watchlist? get selected {
    for (final w in watchlists) {
      if (w.id == selectedId) return w;
    }
    return watchlists.isEmpty ? null : watchlists.first;
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Watchlist>? watchlists,
    String? selectedId,
    String? message,
    bool clearMessage = false,
  }) =>
      WatchlistState(
        status: status ?? this.status,
        watchlists: watchlists ?? this.watchlists,
        selectedId: selectedId ?? this.selectedId,
        message: clearMessage ? null : (message ?? this.message),
      );

  @override
  List<Object?> get props => [status, watchlists, selectedId, message];
}
