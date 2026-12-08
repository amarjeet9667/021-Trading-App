// Drives the Buy/Sell form: live LTP, live balance/holdings and validation.
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/money.dart';
import '../../../holdings/domain/entities/holding.dart';
import '../../../holdings/domain/usecases/watch_holdings.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/entities/stock.dart';
import '../../../market/domain/usecases/market_usecases.dart';
import '../../domain/entities/order.dart';
import '../../domain/services/order_validator.dart';
import '../../domain/usecases/place_order.dart';
import '../../domain/usecases/watch_usecases.dart';

part 'ticket_event.dart';
part 'ticket_state.dart';

class TicketBloc extends Bloc<TicketEvent, TicketState> {
  TicketBloc({
    required String symbol,
    required OrderSide side,
    required GetStock getStock,
    required GetQuote getQuote,
    required WatchQuote watchQuote,
    required WatchBalance watchBalance,
    required WatchHoldings watchHoldings,
    required PlaceOrder placeOrder,
  })  : _placeOrder = placeOrder,
        super(TicketState(
          stock: getStock(symbol),
          side: side,
          quote: getQuote(symbol),
        )) {
    on<SideChanged>((e, emit) => emit(_validated(
        state.copyWith(side: e.side, status: TicketStatus.editing))));
    on<QuantityChanged>((e, emit) => emit(_validated(
        state.copyWith(quantityText: e.text, status: TicketStatus.editing))));
    on<OrderSubmitted>(_onSubmitted);

    // Internal events fed by live streams.
    on<_QuoteUpdated>((e, emit) => emit(_validated(state.copyWith(quote: e.quote))));
    on<_BalanceUpdated>((e, emit) => emit(_validated(state.copyWith(balance: e.balance))));
    on<_HeldUpdated>((e, emit) => emit(_validated(state.copyWith(heldQuantity: e.quantity))));

    _subs = [
      watchQuote(symbol).listen((q) => add(_QuoteUpdated(q))),
      watchBalance().listen((b) => add(_BalanceUpdated(b))),
      watchHoldings().listen((list) {
        final held = list.where((h) => h.symbol == symbol);
        add(_HeldUpdated(held.isEmpty ? 0 : held.first.quantity));
      }),
    ];
  }

  final PlaceOrder _placeOrder;
  late final List<StreamSubscription<dynamic>> _subs;

  TicketState _validated(TicketState s) => s.copyWith(
        validation: OrderValidator.validate(
          rawQuantity: s.quantityText,
          side: s.side,
          ltp: s.quote.ltp,
          balance: s.balance,
          heldQuantity: s.heldQuantity,
        ),
      );

  Future<void> _onSubmitted(OrderSubmitted e, Emitter<TicketState> emit) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: TicketStatus.submitting));
    try {
      final order = await _placeOrder(PlaceOrderParams(
        symbol: state.stock.symbol,
        side: state.side,
        quantity: state.quantity!,
      ));
      emit(state.copyWith(status: TicketStatus.success, order: order));
    } on Failure catch (f) {
      emit(state.copyWith(status: TicketStatus.failure, message: f.message));
      emit(state.copyWith(status: TicketStatus.editing));
    } catch (_) {
      emit(state.copyWith(
          status: TicketStatus.failure, message: 'Order failed. Please retry.'));
      emit(state.copyWith(status: TicketStatus.editing));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
