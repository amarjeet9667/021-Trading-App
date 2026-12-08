// One holding row: qty/avg cost, LTP, current value and P&L.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/holding_view.dart';

class HoldingTile extends StatelessWidget {
  const HoldingTile({super.key, required this.view, required this.onTap});

  final HoldingView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final h = view.holding;
    final pnlColor = AppColors.forSign(view.pnl.paise.sign);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline);
    const tabular = [FontFeature.tabularFigures()];

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(h.symbol,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Text(
                  '${view.pnl.format(showSign: true)} '
                  '(${Formatters.percent(view.pnlPercent)})',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: pnlColor, fontFeatures: tabular),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                    child: Text('${h.quantity} qty \u2022 avg ${h.avgCost.format()}',
                        style: muted)),
                Text('LTP ${view.ltp.format()}',
                    style: muted?.copyWith(fontFeatures: tabular)),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                    child: Text('Invested ${h.invested.format()}', style: muted)),
                Text('Value ${view.currentValue.format()}',
                    style: muted?.copyWith(fontFeatures: tabular)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
