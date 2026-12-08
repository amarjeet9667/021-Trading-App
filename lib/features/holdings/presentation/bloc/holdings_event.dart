part of 'holdings_bloc.dart';

sealed class HoldingsEvent extends Equatable {
  const HoldingsEvent();
  @override
  List<Object?> get props => const [];
}

class HoldingsChanged extends HoldingsEvent {
  const HoldingsChanged(this.holdings);
  final List<Holding> holdings;
  @override
  List<Object?> get props => [holdings];
}

class SnapshotChanged extends HoldingsEvent {
  const SnapshotChanged(this.quotes);
  final Map<String, Quote> quotes;
  @override
  List<Object?> get props => [quotes];
}

class SortChanged extends HoldingsEvent {
  const SortChanged(this.sort);
  final HoldingSort sort;
  @override
  List<Object?> get props => [sort];
}
