part of 'market_bloc.dart';

class MarketState extends Equatable {
  const MarketState({required this.stocks, required this.tickRate});

  final List<Stock> stocks;
  final double tickRate;

  MarketState copyWith({double? tickRate}) =>
      MarketState(stocks: stocks, tickRate: tickRate ?? this.tickRate);

  @override
  List<Object?> get props => [stocks, tickRate];
}
