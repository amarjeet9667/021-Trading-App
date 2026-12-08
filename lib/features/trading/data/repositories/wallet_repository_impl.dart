import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/reactive_value.dart';
import '../../domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({required KeyValueStore store, required Money startingBalance})
      : _store = store,
        _startingBalance = startingBalance,
        _balance = ReactiveValue(startingBalance);

  final KeyValueStore _store;
  final Money _startingBalance;
  final ReactiveValue<Money> _balance;

  @override
  Money get balance => _balance.value;

  @override
  Stream<Money> watchBalance() => _balance.stream;

  @override
  Future<void> load() async {
    final stored = int.tryParse(_store.read(StorageKeys.wallet) ?? '');
    if (stored == null) {
      await save(_startingBalance); // First launch.
    } else {
      _balance.value = Money(stored);
    }
  }

  @override
  Future<void> save(Money balance) async {
    try {
      await _store.write(StorageKeys.wallet, balance.paise.toString());
    } catch (_) {
      throw const StorageFailure('Could not save your balance');
    }
    _balance.value = balance;
  }
}
