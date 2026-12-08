// A position in one stock. [invested] is the exact total cost in paise, so
// partial sells never accumulate rounding error in the cost basis.
import 'package:equatable/equatable.dart';

import '../../../../core/utils/money.dart';

class Holding extends Equatable {
  const Holding({required this.symbol, required this.quantity, required this.invested});

  final String symbol;
  final int quantity;
  final Money invested;

  Money get avgCost => invested.dividedBy(quantity);

  @override
  List<Object?> get props => [symbol, quantity, invested];
}
