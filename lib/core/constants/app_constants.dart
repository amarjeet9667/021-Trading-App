// App-wide constants. No magic numbers elsewhere in the code base.

abstract final class AppConstants {
  // Mock feed
  static const Duration feedTickInterval = Duration(milliseconds: 50);
  static const Duration uiSnapshotInterval = Duration(milliseconds: 250);
  static const int tickSizePaise = 5; // NSE tick size: Rs 0.05
  static const int maxTickSteps = 3; // Max move per tick = 3 * tick size
  static const int circuitLimitPercent = 20; // Daily price band
  static const double maxTicksPerSecondPerStock = 20;
  static const List<double> tickRateOptions = [0.5, 1, 2, 5, 10];

  // Trading
  static const int maxOrderQuantity = 100000;
  static const int maxStoredOrders = 500;

  // Watchlist
  static const int maxWatchlists = 20;
  static const int maxWatchlistNameLength = 30;
  static const String defaultWatchlistName = 'My Watchlist';

  // UI
  static const Duration flashDuration = Duration(milliseconds: 450);
  static const double quoteRowHeight = 64;
}

abstract final class StorageKeys {
  static const String watchlists = 'watchlists_v1';
  static const String wallet = 'wallet_paise_v1';
  static const String holdings = 'holdings_v1';
  static const String orders = 'orders_v1';
}

abstract final class AppRoutes {
  static const String home = '/';
  static const String ticket = '/ticket';
  static const String confirmation = '/confirmation';
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}
