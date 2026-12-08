// Live Prices screen: all 10 stocks, each row bound to its own symbol stream.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/market_bloc.dart';
import '../widgets/live_quote_builder.dart';
import '../widgets/quote_tile.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MarketBloc>(),
      child: const _MarketView(),
    );
  }
}

class _MarketView extends StatelessWidget {
  const _MarketView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      builder: (context, state) {
        final totalRate = (state.tickRate * state.stocks.length).toStringAsFixed(0);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Market'),
            actions: [
              Center(
                child: Text('$totalRate ticks/s',
                    style: Theme.of(context).textTheme.labelMedium),
              ),
              // Stress-test control, only in dev/staging flavors.
              if (sl<AppConfig>().enableDebugTools)
                PopupMenuButton<double>(
                  icon: const Icon(Icons.speed),
                  tooltip: 'Tick rate per stock',
                  initialValue: state.tickRate,
                  onSelected: (rate) =>
                      context.read<MarketBloc>().add(TickRateChanged(rate)),
                  itemBuilder: (_) => [
                    for (final rate in AppConstants.tickRateOptions)
                      PopupMenuItem(value: rate, child: Text('$rate ticks/s per stock')),
                  ],
                ),
            ],
          ),
          body: ListView.separated(
            itemCount: state.stocks.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final stock = state.stocks[index];
              return LiveQuoteBuilder(
                key: ValueKey(stock.symbol),
                symbol: stock.symbol,
                builder: (context, quote) => QuoteTile(
                  stock: stock,
                  quote: quote,
                  onTap: () => AppRouter.openTicket(context, stock.symbol),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
