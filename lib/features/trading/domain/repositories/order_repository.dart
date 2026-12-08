import '../entities/order.dart';

abstract class OrderRepository {
  Future<void> load();
  List<Order> get orders; // Newest first.
  Stream<List<Order>> watch();
  Future<void> add(Order order);
}
