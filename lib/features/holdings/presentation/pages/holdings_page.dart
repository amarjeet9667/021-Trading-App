// Portfolio screen: aggregate summary, sort control and live P&L rows.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/holding_view.dart';
import '../bloc/holdings_bloc.dart';
import '../widgets/holding_tile.dart';

class HoldingsPage extends StatelessWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HoldingsBloc>(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Holdings')),
        body: BlocBuilder<HoldingsBloc, HoldingsState>(
          builder: (context, state) {
            if (!state.loaded) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.views.isEmpty) {
              return const EmptyState(
                icon: Icons.pie_chart_outline,
                title: 'No holdings yet',
                message: 'Buy a stock from the Market or Watchlist tab to build your portfolio.',
              );
            }
            return Column(
              children: [
                _SummaryCard(summary: state.summary),
                _SortBar(selected: state.sort),
                Expanded(
                  child: ListView.separated(
                    itemCount: state.views.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) {
                      final view = state.views[i];
                      return HoldingTile(
                        key: ValueKey(view.holding.symbol),
                        view: view,
                        onTap: () =>
                            AppRouter.openTicket(context, view.holding.symbol),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final PortfolioSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.forSign(summary.pnl.paise.sign);
    Widget stat(String label, String value, {Color? valueColor}) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline)),
              const SizedBox(height: 2),
              Text(value,
                  style: theme.textTheme.titleSmall?.copyWith(color: valueColor)),
            ],
          ),
        );

    return Card(
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total P&L', style: theme.textTheme.bodySmall),
            Text(
              '${summary.pnl.format(showSign: true)} '
              '(${Formatters.percent(summary.pnlPercent)})',
              style: theme.textTheme.headlineSmall?.copyWith(color: color),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              stat('Invested', summary.invested.format()),
              stat('Current value', summary.currentValue.format()),
            ]),
          ],
        ),
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.selected});
  final HoldingSort selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SegmentedButton<HoldingSort>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: HoldingSort.pnl, label: Text('P&L')),
          ButtonSegment(value: HoldingSort.symbol, label: Text('Symbol')),
          ButtonSegment(value: HoldingSort.value, label: Text('Value')),
        ],
        selected: {selected},
        onSelectionChanged: (s) =>
            context.read<HoldingsBloc>().add(SortChanged(s.first)),
      ),
    );
  }
}
