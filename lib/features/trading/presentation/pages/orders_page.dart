// Wallet balance and persisted order history.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders_cubit.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrdersCubit>(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Orders')),
        body: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            return Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(AppSpacing.md),
                  child: ListTile(
                    title: const Text('Available balance'),
                    trailing: Text(state.balance.format(),
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
                Expanded(
                  child: state.orders.isEmpty
                      ? const EmptyState(
                          icon: Icons.receipt_long,
                          title: 'No orders yet',
                          message: 'Orders you place will appear here.',
                        )
                      : ListView.separated(
                          itemCount: state.orders.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (_, i) => _OrderTile(order: state.orders[i]),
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

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final color = order.side == OrderSide.buy ? AppColors.up : AppColors.down;
    return ListTile(
      leading: Text(order.side.label,
          style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      title: Text('${order.symbol}  \u2022  ${order.quantity} @ ${order.price.format()}'),
      subtitle: Text(Formatters.dateTime(order.placedAt)),
      trailing: Text(order.value.format()),
    );
  }
}
