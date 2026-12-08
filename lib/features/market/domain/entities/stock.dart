// Static stock identity (what the instrument is).
import 'package:equatable/equatable.dart';

import '../../../../core/utils/money.dart';

class Stock extends Equatable {
  const Stock({required this.symbol, required this.name, required this.basePrice});

  final String symbol;
  final String name;

  /// Previous close used to seed the mock feed.
  final Money basePrice;

  @override
  List<Object?> get props => [symbol, name, basePrice];
}
