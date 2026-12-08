// A completed (simulated) market order.
import 'package:equatable/equatable.dart';

import '../../../../core/utils/money.dart';

enum OrderSide {
  buy,
  sell;

  String get label => this == buy ? 'BUY' : 'SELL';
}

class Order extends Equatable {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.placedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Execution price (LTP at the moment of submission).
  final Money price;
  final DateTime placedAt;

  Money get value => price.times(quantity);

  @override
  List<Object?> get props => [id, symbol, side, quantity, price, placedAt];
}
