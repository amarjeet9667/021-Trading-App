// Environment (flavor) configuration. Each entry point picks one flavor.

enum Flavor { dev, staging, prod }

class AppConfig {
  const AppConfig._({
    required this.flavor,
    required this.appName,
    required this.initialTicksPerSecondPerStock,
    required this.enableDebugTools,
    required this.enableLogs,
    required this.startingBalancePaise,
  });

  const AppConfig.dev()
      : this._(
          flavor: Flavor.dev,
          appName: '021 Trading (Dev)',
          initialTicksPerSecondPerStock: 1.0,
          enableDebugTools: true,
          enableLogs: true,
          startingBalancePaise: 100000000, // Rs 10,00,000.00
        );

  const AppConfig.staging()
      : this._(
          flavor: Flavor.staging,
          appName: '021 Trading (Staging)',
          initialTicksPerSecondPerStock: 2.0,
          enableDebugTools: true,
          enableLogs: true,
          startingBalancePaise: 100000000,
        );

  const AppConfig.prod()
      : this._(
          flavor: Flavor.prod,
          appName: '021 Trading',
          initialTicksPerSecondPerStock: 1.0,
          enableDebugTools: false,
          enableLogs: false,
          startingBalancePaise: 100000000,
        );

  final Flavor flavor;
  final String appName;

  /// Mock feed rate for each of the 10 stocks.
  final double initialTicksPerSecondPerStock;

  /// Shows the tick-rate stress menu on the Market screen.
  final bool enableDebugTools;
  final bool enableLogs;

  /// Wallet balance used on first launch (in paise).
  final int startingBalancePaise;

  bool get isProd => flavor == Flavor.prod;
}
