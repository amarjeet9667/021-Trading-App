// Root widget: theme, routing and feed lifecycle handling.
import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/market/domain/repositories/market_repository.dart';

class TradingApp extends StatefulWidget {
  const TradingApp({super.key});

  @override
  State<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends State<TradingApp> with WidgetsBindingObserver {
  final MarketRepository _market = sl<MarketRepository>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Pause ticks in background to save battery; resume keeps latest prices.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _market.startFeed();
    } else if (state == AppLifecycleState.paused) {
      _market.stopFeed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = sl<AppConfig>();
    return MaterialApp(
      title: config.appName,
      debugShowCheckedModeBanner: !config.isProd,
      theme: AppTheme.dark,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
