// Bottom sheet listing the available stocks; returns the newly picked symbols.
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../market/domain/entities/stock.dart';

class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({super.key, required this.stocks, required this.existing});

  final List<Stock> stocks;
  final List<String> existing;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<Stock> stocks,
    required List<String> existing,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StockPickerSheet(stocks: stocks, existing: existing),
    );
  }

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final Set<String> _picked = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text('Add stocks', style: Theme.of(context).textTheme.titleMedium),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final stock in widget.stocks)
                  CheckboxListTile(
                    // Already-added stocks are shown checked and disabled.
                    value: widget.existing.contains(stock.symbol) ||
                        _picked.contains(stock.symbol),
                    onChanged: widget.existing.contains(stock.symbol)
                        ? null
                        : (v) => setState(() => v == true
                            ? _picked.add(stock.symbol)
                            : _picked.remove(stock.symbol)),
                    title: Text(stock.symbol),
                    subtitle: Text(stock.name),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _picked.isEmpty
                    ? null
                    : () => Navigator.pop(context, _picked.toList()),
                child: Text(_picked.isEmpty ? 'Select stocks' : 'Add ${_picked.length}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
