import '../../../../core/utils/money.dart';
import '../../domain/entities/holding.dart';

abstract final class HoldingMapper {
  static Map<String, dynamic> toJson(Holding h) => {
        'symbol': h.symbol,
        'quantity': h.quantity,
        'invested': h.invested.paise,
      };

  static Holding fromJson(Map<String, dynamic> json) => Holding(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        invested: Money(json['invested'] as int),
      );
}
