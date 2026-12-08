import '../../../../core/utils/money.dart';
import '../../domain/entities/order.dart';

abstract final class OrderMapper {
  static Map<String, dynamic> toJson(Order o) => {
        'id': o.id,
        'symbol': o.symbol,
        'side': o.side.name,
        'quantity': o.quantity,
        'price': o.price.paise,
        'placedAt': o.placedAt.toIso8601String(),
      };

  static Order fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: OrderSide.values.byName(json['side'] as String),
        quantity: json['quantity'] as int,
        price: Money(json['price'] as int),
        placedAt: DateTime.parse(json['placedAt'] as String),
      );
}
