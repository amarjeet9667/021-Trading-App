import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/utils/reactive_value.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_mapper.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._store);

  final KeyValueStore _store;
  final ReactiveValue<List<Order>> _orders = ReactiveValue(const []);

  @override
  List<Order> get orders => _orders.value;

  @override
  Stream<List<Order>> watch() => _orders.stream;

  @override
  Future<void> load() async {
    final raw = _store.read(StorageKeys.orders);
    if (raw == null) return;
    try {
      _orders.value = (jsonDecode(raw) as List<dynamic>)
          .map((e) => OrderMapper.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      _orders.value = const []; // Corrupt data: start clean.
    }
  }

  @override
  Future<void> add(Order order) async {
    // Newest first, capped to keep storage small.
    final next = [order, ..._orders.value]
        .take(AppConstants.maxStoredOrders)
        .toList(growable: false);
    try {
      await _store.write(
        StorageKeys.orders,
        jsonEncode(next.map(OrderMapper.toJson).toList()),
      );
    } catch (_) {
      throw const StorageFailure('Could not save order history');
    }
    _orders.value = next;
  }
}
