// Read model: a holding combined with its live price.
import 'package:equatable/equatable.dart';

import '../../../../core/utils/money.dart';
import 'holding.dart';

class HoldingView extends Equatable {
  const HoldingView({required this.holding, required this.ltp});

  final Holding holding;
  final Money ltp;

  Money get currentValue => ltp.times(holding.quantity);
  Money get pnl => currentValue - holding.invested;
  double get pnlPercent => pnl.percentOf(holding.invested);

  @override
  List<Object?> get props => [holding, ltp];
}

class PortfolioSummary extends Equatable {
  const PortfolioSummary({
    this.invested = Money.zero,
    this.currentValue = Money.zero,
  });

  final Money invested;
  final Money currentValue;

  Money get pnl => currentValue - invested;
  double get pnlPercent => pnl.percentOf(invested);

  @override
  List<Object?> get props => [invested, currentValue];
}

enum HoldingSort { pnl, symbol, value }
