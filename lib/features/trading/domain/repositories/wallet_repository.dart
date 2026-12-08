import '../../../../core/utils/money.dart';

abstract class WalletRepository {
  Future<void> load();
  Money get balance;
  Stream<Money> watchBalance();
  Future<void> save(Money balance);
}
