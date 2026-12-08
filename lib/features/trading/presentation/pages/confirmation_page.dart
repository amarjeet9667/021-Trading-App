// Order confirmation shown after a successful submit.
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/order.dart';

class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text(value, style: theme.textTheme.bodyLarge)],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 72, color: AppColors.up),
            const SizedBox(height: AppSpacing.md),
            Text('${order.side.label} ${order.symbol} executed',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            row('Quantity', '${order.quantity}'),
            row('Executed price', order.price.format()),
            row('Order value', order.value.format()),
            row('Order ID', order.id),
            row('Time', Formatters.dateTime(order.placedAt)),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
