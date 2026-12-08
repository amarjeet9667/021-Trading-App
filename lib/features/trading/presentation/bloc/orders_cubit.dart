// Order history + wallet balance for the Orders tab.
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/money.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/watch_usecases.dart';

class OrdersState extends Equatable {
  const OrdersState({this.balance = Money.zero, this.orders = const []});

  final Money balance;
  final List<Order> orders;

  OrdersState copyWith({Money? balance, List<Order>? orders}) =>
      OrdersState(balance: balance ?? this.balance, orders: orders ?? this.orders);

  @override
  List<Object?> get props => [balance, orders];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required WatchBalance watchBalance, required WatchOrders watchOrders})
      : super(const OrdersState()) {
    _subs = [
      watchBalance().listen((b) => emit(state.copyWith(balance: b))),
      watchOrders().listen((o) => emit(state.copyWith(orders: o))),
    ];
  }

  late final List<StreamSubscription<dynamic>> _subs;

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
