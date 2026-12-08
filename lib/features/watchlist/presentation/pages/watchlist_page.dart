// Watchlist screen: switch lists, add/reorder/remove stocks, live prices.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../market/domain/usecases/market_usecases.dart';
import '../../../market/presentation/widgets/live_quote_builder.dart';
import '../../../market/presentation/widgets/quote_tile.dart';
import '../../domain/entities/watchlist.dart';
import '../bloc/watchlist_bloc.dart';
import '../widgets/name_dialog.dart';
import '../widgets/stock_picker_sheet.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WatchlistBloc>()..add(const WatchlistStarted()),
      child: const _WatchlistView(),
    );
  }
}

class _WatchlistView extends StatelessWidget {
  const _WatchlistView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistBloc, WatchlistState>(
      listenWhen: (p, c) => c.message != null && p.message != c.message,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message!))),
      builder: (context, state) {
        final selected = state.selected;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlist'),
            actions: [
              IconButton(
                tooltip: 'New watchlist',
                icon: const Icon(Icons.playlist_add),
                onPressed: () => _create(context),
              ),
              if (selected != null)
                PopupMenuButton<String>(
                  onSelected: (v) => v == 'rename'
                      ? _rename(context, selected)
                      : _confirmDelete(context, selected),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          floatingActionButton: selected == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addStocks(context, selected),
                  icon: const Icon(Icons.add),
                  label: const Text('Add stocks'),
                ),
          body: _body(context, state, selected),
        );
      },
    );
  }

  Widget _body(BuildContext context, WatchlistState state, Watchlist? selected) {
    if (state.status == WatchlistStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (selected == null) {
      return EmptyState(
        icon: Icons.list_alt,
        title: 'No watchlists yet',
        message: 'Create a watchlist to track your favourite stocks.',
        actionLabel: 'Create watchlist',
        onAction: () => _create(context),
      );
    }
    return Column(
      children: [
        _WatchlistChips(state: state),
        Expanded(
          child: selected.symbols.isEmpty
              ? EmptyState(
                  icon: Icons.show_chart,
                  title: 'This watchlist is empty',
                  message: 'Add stocks to see live prices here.',
                  actionLabel: 'Add stocks',
                  onAction: () => _addStocks(context, selected),
                )
              : _SymbolList(watchlist: selected),
        ),
      ],
    );
  }

  Future<void> _create(BuildContext context) async {
    final bloc = context.read<WatchlistBloc>();
    final name = await showNameDialog(context, title: 'New watchlist');
    if (name != null) bloc.add(WatchlistCreated(name));
  }

  Future<void> _rename(BuildContext context, Watchlist w) async {
    final bloc = context.read<WatchlistBloc>();
    final name = await showNameDialog(context, title: 'Rename watchlist', initial: w.name);
    if (name != null) bloc.add(WatchlistRenamed(w.id, name));
  }

  Future<void> _confirmDelete(BuildContext context, Watchlist w) async {
    final bloc = context.read<WatchlistBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${w.name}"?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) bloc.add(WatchlistDeleted(w.id));
  }

  Future<void> _addStocks(BuildContext context, Watchlist w) async {
    final bloc = context.read<WatchlistBloc>();
    final picked = await StockPickerSheet.show(
      context,
      stocks: sl<GetStocks>()(),
      existing: w.symbols,
    );
    if (picked != null && picked.isNotEmpty) bloc.add(SymbolsAdded(w.id, picked));
  }
}

class _WatchlistChips extends StatelessWidget {
  const _WatchlistChips({required this.state});
  final WatchlistState state;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        itemCount: state.watchlists.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final w = state.watchlists[i];
          return ChoiceChip(
            label: Text('${w.name} (${w.symbols.length})'),
            selected: w.id == state.selected?.id,
            onSelected: (_) =>
                context.read<WatchlistBloc>().add(WatchlistSelected(w.id)),
          );
        },
      ),
    );
  }
}

class _SymbolList extends StatelessWidget {
  const _SymbolList({required this.watchlist});
  final Watchlist watchlist;

  @override
  Widget build(BuildContext context) {
    final getStock = sl<GetStock>();
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 88), // Space for the FAB.
      itemCount: watchlist.symbols.length,
      onReorder: (oldIndex, newIndex) => context
          .read<WatchlistBloc>()
          .add(SymbolsReordered(watchlist.id, oldIndex, newIndex)),
      itemBuilder: (context, index) {
        final symbol = watchlist.symbols[index];
        final stock = getStock(symbol);
        // Stable key per (watchlist, symbol) keeps price binding correct
        // after reorder/remove.
        return Dismissible(
          key: ValueKey('${watchlist.id}:$symbol'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red.shade700,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => context
              .read<WatchlistBloc>()
              .add(SymbolRemoved(watchlist.id, symbol)),
          child: LiveQuoteBuilder(
            symbol: symbol,
            builder: (context, quote) => QuoteTile(
              stock: stock,
              quote: quote,
              onTap: () => AppRouter.openTicket(context, symbol),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.md),
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
