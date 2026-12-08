// Dense row: symbol/name on the left, LTP + change on the right.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/quote.dart';
import '../../domain/entities/stock.dart';
import 'price_flash.dart';

class QuoteTile extends StatelessWidget {
  const QuoteTile({
    super.key,
    required this.stock,
    required this.quote,
    this.onTap,
    this.trailing,
  });

  final Stock stock;
  final Quote quote;
  final VoidCallback? onTap;

  /// Optional widget after the price column (e.g. drag handle).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.forSign(quote.change.paise.sign);
    const tabular = [FontFeature.tabularFigures()];

    return PriceFlash(
      quote: quote,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppConstants.quoteRowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stock.symbol,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      Text(stock.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.outline)),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(quote.ltp.format(),
                        style: theme.textTheme.titleMedium?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontFeatures: tabular)),
                    Text(
                      '${quote.change.format(showSign: true)}  '
                      '(${Formatters.percent(quote.changePercent)})',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: color, fontFeatures: tabular),
                    ),
                  ],
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
