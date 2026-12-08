// Holds market-screen settings (the debug tick rate). Prices themselves flow
// through per-row QuoteCubits, not through this bloc.
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/stock.dart';
import '../../domain/usecases/market_usecases.dart';

part 'market_event.dart';
part 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  MarketBloc({
    required GetStocks getStocks,
    required SetTickRate setTickRate,
    required double initialTickRate,
  })  : _setTickRate = setTickRate,
        super(MarketState(stocks: getStocks(), tickRate: initialTickRate)) {
    on<TickRateChanged>((event, emit) {
      _setTickRate(event.ticksPerSecondPerStock);
      emit(state.copyWith(tickRate: event.ticksPerSecondPerStock));
    });
  }

  final SetTickRate _setTickRate;
}
