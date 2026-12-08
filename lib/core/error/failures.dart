// Domain-level errors. Blocs catch these and surface [message] to the UI.

class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class MarketDataFailure extends Failure {
  const MarketDataFailure(super.message);
}
