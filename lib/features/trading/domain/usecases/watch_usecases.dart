import '../../../../core/utils/money.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';
import '../repositories/wallet_repository.dart';

class WatchBalance {
  const WatchBalance(this._repo);
  final WalletRepository _repo;
  Stream<Money> call() => _repo.watchBalance();
}

class WatchOrders {
  const WatchOrders(this._repo);
  final OrderRepository _repo;
  Stream<List<Order>> call() => _repo.watch();
}
