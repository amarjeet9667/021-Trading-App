// JSON <-> entity mapping for persistence.
import '../../domain/entities/watchlist.dart';

abstract final class WatchlistMapper {
  static Map<String, dynamic> toJson(Watchlist w) =>
      {'id': w.id, 'name': w.name, 'symbols': w.symbols};

  static Watchlist fromJson(Map<String, dynamic> json) => Watchlist(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: (json['symbols'] as List<dynamic>).cast<String>(),
      );
}
