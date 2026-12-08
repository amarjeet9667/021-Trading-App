// Buy/Sell ticket: live LTP, live order value, inline validation.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../market/presentation/widgets/price_flash.dart';
import '../../domain/entities/order.dart';
import '../bloc/ticket_bloc.dart';
import '../ticket_args.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.args});

  final TicketArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TicketBloc>(param1: args),
      child: BlocListener<TicketBloc, TicketState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: (context, state) {
          if (state.status == TicketStatus.success) {
            Navigator.pushReplacementNamed(context, AppRoutes.confirmation,
                arguments: state.order);
          } else if (state.status == TicketStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: const _TicketView(),
      ),
    );
  }
}

class _TicketView extends StatefulWidget {
  const _TicketView();

  @override
  State<_TicketView> createState() => _TicketViewState();
}

class _TicketViewState extends State<_TicketView> {
  final TextEditingController _qty = TextEditingController();

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const tabular = [FontFeature.tabularFigures()];

    return BlocBuilder<TicketBloc, TicketState>(
      builder: (context, state) {
        final isBuy = state.side == OrderSide.buy;
        final sideColor = isBuy ? AppColors.up : AppColors.down;
        final ltpColor = AppColors.forSign(state.quote.change.paise.sign);

        return Scaffold(
          appBar: AppBar(title: Text(state.stock.symbol)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(state.stock.name, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              // Live LTP with flash.
              PriceFlash(
                quote: state.quote,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(state.quote.ltp.format(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                              color: ltpColor, fontFeatures: tabular)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${state.quote.change.format(showSign: true)} '
                        '(${Formatters.percent(state.quote.changePercent)})',
                        style: theme.textTheme.bodyMedium?.copyWith(color: ltpColor),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<OrderSide>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: OrderSide.buy, label: Text('BUY')),
                  ButtonSegment(value: OrderSide.sell, label: Text('SELL')),
                ],
                selected: {state.side},
                onSelectionChanged: (s) =>
                    context.read<TicketBloc>().add(SideChanged(s.first)),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _qty,
                // No input filter on purpose: invalid input shows an inline error.
                keyboardType: const TextInputType.numberWithOptions(
                    signed: true, decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: const OutlineInputBorder(),
                  errorText: state.error,
                  errorMaxLines: 2,
                ),
                onChanged: (v) => context.read<TicketBloc>().add(QuantityChanged(v)),
              ),
              const SizedBox(height: AppSpacing.md),
              _InfoRow('Order value', state.orderValue.format(), bold: true),
              _InfoRow('Available balance', state.balance.format()),
              _InfoRow('Held quantity', '${state.heldQuantity}'),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: sideColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: state.canSubmit
                    ? () => context.read<TicketBloc>().add(const OrderSubmitted())
                    : null,
                child: state.status == TicketStatus.submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text('${state.side.label} ${state.stock.symbol}'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: style)],
      ),
    );
  }
}
