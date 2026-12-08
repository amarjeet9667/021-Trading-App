// Single place for order rules: used live by the ticket form AND again
// at submission time by PlaceOrder (never trust the UI alone).
import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/money.dart';
import '../entities/order.dart';

class OrderValidation extends Equatable {
  const OrderValidation({this.quantity, this.error});

  final int? quantity;
  final String? error;

  bool get isValid => quantity != null && error == null;

  @override
  List<Object?> get props => [quantity, error];
}

abstract final class OrderValidator {
  static final RegExp _digits = RegExp(r'^[0-9]+$');

  static OrderValidation validate({
    required String rawQuantity,
    required OrderSide side,
    required Money ltp,
    required Money balance,
    required int heldQuantity,
  }) {
    final text = rawQuantity.trim();
    if (text.isEmpty) return const OrderValidation(); // Untouched field.

    if (text.startsWith('-')) {
      return const OrderValidation(error: 'Quantity cannot be negative');
    }
    if (!_digits.hasMatch(text)) {
      return const OrderValidation(error: 'Enter a whole number of shares');
    }
    final qty = int.tryParse(text);
    if (qty == null || qty > AppConstants.maxOrderQuantity) {
      return const OrderValidation(
          error: 'Maximum ${AppConstants.maxOrderQuantity} shares per order');
    }
    if (qty == 0) {
      return const OrderValidation(error: 'Quantity must be at least 1');
    }

    if (side == OrderSide.buy) {
      final cost = ltp.times(qty);
      if (cost > balance) {
        return OrderValidation(
          error: 'Insufficient balance: need ${cost.format()}, '
              'available ${balance.format()}',
        );
      }
    } else {
      if (heldQuantity == 0) {
        return const OrderValidation(error: 'You do not hold this stock');
      }
      if (qty > heldQuantity) {
        return OrderValidation(error: 'You only hold $heldQuantity shares');
      }
    }
    return OrderValidation(quantity: qty);
  }
}
