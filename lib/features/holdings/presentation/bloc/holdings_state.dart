part of 'holdings_bloc.dart';

class HoldingsState extends Equatable {
  const HoldingsState({
    this.loaded = false,
    this.sort = HoldingSort.pnl, // Default: P&L descending.
    this.views = const [],
    this.summary = const PortfolioSummary(),
  });

  final bool loaded;
  final HoldingSort sort;
  final List<HoldingView> views;
  final PortfolioSummary summary;

  @override
  List<Object?> get props => [loaded, sort, views, summary];
}
