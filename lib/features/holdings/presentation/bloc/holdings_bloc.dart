// Combines persisted holdings with THROTTLED market snapshots into one
// consistent list + summary, so rows and totals can never disagree.
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/usecases/market_usecases.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/holding_view.dart';
import '../../domain/services/portfolio_calculator.dart';
import '../../domain/usecases/watch_holdings.dart';

part 'holdings_event.dart';
part 'holdings_state.dart';

class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  HoldingsBloc({
    required WatchHoldings watchHoldings,
    required WatchSnapshots watchSnapshots,
    required GetSnapshot getSnapshot,
  })  : _snapshot = getSnapshot(),
        super(const HoldingsState()) {
    on<HoldingsChanged>((e, emit) {
      _holdings = e.holdings;
      emit(_compute(state.sort));
    });
    on<SnapshotChanged>((e, emit) {
      _snapshot = e.quotes;
      emit(_compute(state.sort));
    });
    on<SortChanged>((e, emit) => emit(_compute(e.sort)));

    _subs = [
      watchHoldings().listen((h) => add(HoldingsChanged(h))),
      watchSnapshots().listen((q) => add(SnapshotChanged(q))),
    ];
  }

  List<Holding> _holdings = const [];
  Map<String, Quote> _snapshot;
  late final List<StreamSubscription<dynamic>> _subs;

  HoldingsState _compute(HoldingSort sort) {
    final views = PortfolioCalculator.sort(
      PortfolioCalculator.buildViews(_holdings, _snapshot),
      sort,
    );
    return HoldingsState(
      loaded: true,
      sort: sort,
      views: views,
      summary: PortfolioCalculator.summarize(views),
    );
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
