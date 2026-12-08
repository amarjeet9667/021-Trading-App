// Common startup sequence shared by every flavor.
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/utils/app_bloc_observer.dart';
import 'features/market/domain/repositories/market_repository.dart';

Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (config.enableLogs) Bloc.observer = AppBlocObserver();

  await configureDependencies(config);

  // The mock feed is the single source of prices, start it once here.
  sl<MarketRepository>().startFeed();

  runApp(const TradingApp());
}
