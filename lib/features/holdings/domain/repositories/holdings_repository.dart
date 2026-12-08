import '../entities/holding.dart';

abstract class HoldingsRepository {
  Future<void> load();
  List<Holding> get holdings;

  /// Emits current holdings immediately, then on every change.
  Stream<List<Holding>> watch();

  Future<void> save(List<Holding> holdings);
}
