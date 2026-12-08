// Executes a market order at the LTP read at the moment of submission.
// Updates wallet, holdings and order history, rolling back if saving fails.
import '../../../../core/error/failures.dart';
import '../../../../core/utils/money.dart';
import '../../../holdings/domain/entities/holding.dart';
import '../../../holdings/domain/repositories/holdings_repository.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';
import '../repositories/wallet_repository.dart';
import '../services/order_validator.dart';

class PlaceOrderParams {
  const PlaceOrderParams({
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;
}

class PlaceOrder {
  PlaceOrder({
    required MarketRepository market,
    required WalletRepository wallet,
    required HoldingsRepository holdings,
    required OrderRepository orders,
    DateTime Function()? clock,
  })  : _market = market,
        _wallet = wallet,
        _holdings = holdings,
        _orders = orders,
        _clock = clock ?? DateTime.now;

  final MarketRepository _market;
  final WalletRepository _wallet;
  final HoldingsRepository _holdings;
  final OrderRepository _orders;
  final DateTime Function() _clock;

  bool _busy = false; // Guards against double-submit.

  Future<Order> call(PlaceOrderParams p) async {
    if (_busy) throw const ValidationFailure('Another order is being processed');
    _busy = true;
    try {
      return await _execute(p);
    } finally {
      _busy = false;
    }
  }

  Future<Order> _execute(PlaceOrderParams p) async {
    // 1. Price is captured once, right now.
    final ltp = _market.quoteOf(p.symbol).ltp;
    final oldBalance = _wallet.balance;
    final oldHoldings = _holdings.holdings;
    final existing = _find(oldHoldings, p.symbol);

    // 2. Re-validate against fresh data.
    final check = OrderValidator.validate(
      rawQuantity: p.quantity.toString(),
      side: p.side,
      ltp: ltp,
      balance: oldBalance,
      heldQuantity: existing?.quantity ?? 0,
    );
    if (check.error != null) throw ValidationFailure(check.error!);

    // 3. Compute new state (pure integer maths).
    final value = ltp.times(p.quantity);
    final newBalance = p.side == OrderSide.buy ? oldBalance - value : oldBalance + value;
    final newHoldings = p.side == OrderSide.buy
        ? _applyBuy(oldHoldings, existing, p, value)
        : _applySell(oldHoldings, existing!, p.quantity);

    final now = _clock();
    final order = Order(
      id: 'ORD${now.microsecondsSinceEpoch}',
      symbol: p.symbol,
      side: p.side,
      quantity: p.quantity,
      price: ltp,
      placedAt: now,
    );

    // 4. Persist; undo everything if any write fails.
    try {
      await _holdings.save(newHoldings);
      await _wallet.save(newBalance);
      await _orders.add(order);
    } catch (_) {
      await _rollback(oldHoldings, oldBalance);
      throw const StorageFailure('Order could not be saved. Nothing was changed.');
    }
    return order;
  }

  Holding? _find(List<Holding> list, String symbol) {
    for (final h in list) {
      if (h.symbol == symbol) return h;
    }
    return null;
  }

  List<Holding> _applyBuy(
      List<Holding> all, Holding? existing, PlaceOrderParams p, Money value) {
    final updated = Holding(
      symbol: p.symbol,
      quantity: (existing?.quantity ?? 0) + p.quantity,
      invested: (existing?.invested ?? Money.zero) + value,
    );
    if (existing == null) return [...all, updated];
    return [for (final h in all) h.symbol == p.symbol ? updated : h];
  }

  List<Holding> _applySell(List<Holding> all, Holding existing, int qty) {
    final remaining = existing.quantity - qty;
    if (remaining == 0) {
      return all.where((h) => h.symbol != existing.symbol).toList();
    }
    // Remove cost proportionally to the quantity sold.
    final soldCost = existing.invested.times(qty).dividedBy(existing.quantity);
    final updated = Holding(
      symbol: existing.symbol,
      quantity: remaining,
      invested: existing.invested - soldCost,
    );
    return [for (final h in all) h.symbol == existing.symbol ? updated : h];
  }

  Future<void> _rollback(List<Holding> holdings, Money balance) async {
    try {
      await _holdings.save(holdings);
      await _wallet.save(balance);
    } catch (_) {
      // Best effort: storage itself is failing.
    }
  }
}
