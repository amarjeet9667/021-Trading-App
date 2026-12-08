part of 'market_bloc.dart';

sealed class MarketEvent extends Equatable {
  const MarketEvent();
  @override
  List<Object?> get props => const [];
}

class TickRateChanged extends MarketEvent {
  const TickRateChanged(this.ticksPerSecondPerStock);
  final double ticksPerSecondPerStock;
  @override
  List<Object?> get props => [ticksPerSecondPerStock];
}
