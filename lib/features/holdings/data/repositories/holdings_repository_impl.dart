import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/utils/reactive_value.dart';
import '../../domain/entities/holding.dart';
import '../../domain/repositories/holdings_repository.dart';
import '../models/holding_mapper.dart';

class HoldingsRepositoryImpl implements HoldingsRepository {
  HoldingsRepositoryImpl(this._store);

  final KeyValueStore _store;
  final ReactiveValue<List<Holding>> _holdings = ReactiveValue(const []);

  @override
  List<Holding> get holdings => _holdings.value;

  @override
  Stream<List<Holding>> watch() => _holdings.stream;

  @override
  Future<void> load() async {
    final raw = _store.read(StorageKeys.holdings);
    if (raw == null) return;
    try {
      _holdings.value = (jsonDecode(raw) as List<dynamic>)
          .map((e) => HoldingMapper.fromJson(e as Map<String, dynamic>))
          .where((h) => h.quantity > 0)
          .toList(growable: false);
    } catch (_) {
      _holdings.value = const []; // Corrupt data: start clean.
    }
  }

  @override
  Future<void> save(List<Holding> holdings) async {
    try {
      await _store.write(
        StorageKeys.holdings,
        jsonEncode(holdings.map(HoldingMapper.toJson).toList()),
      );
    } catch (_) {
      throw const StorageFailure('Could not save your holdings');
    }
    _holdings.value = List.unmodifiable(holdings);
  }
}
