// Dependency injection (get_it): the only place that wires layers together.
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/holdings/data/repositories/holdings_repository_impl.dart';
import '../../features/holdings/domain/repositories/holdings_repository.dart';
import '../../features/holdings/domain/usecases/watch_holdings.dart';
import '../../features/holdings/presentation/bloc/holdings_bloc.dart';
import '../../features/market/data/datasources/mock_market_feed.dart';
import '../../features/market/data/datasources/stock_catalog.dart';
import '../../features/market/data/repositories/market_repository_impl.dart';
import '../../features/market/domain/repositories/market_repository.dart';
import '../../features/market/domain/usecases/market_usecases.dart';
import '../../features/market/presentation/bloc/market_bloc.dart';
import '../../features/market/presentation/bloc/quote_cubit.dart';
import '../../features/trading/data/repositories/order_repository_impl.dart';
import '../../features/trading/data/repositories/wallet_repository_impl.dart';
import '../../features/trading/domain/repositories/order_repository.dart';
import '../../features/trading/domain/repositories/wallet_repository.dart';
import '../../features/trading/domain/usecases/place_order.dart';
import '../../features/trading/domain/usecases/watch_usecases.dart';
import '../../features/trading/presentation/bloc/orders_cubit.dart';
import '../../features/trading/presentation/bloc/ticket_bloc.dart';
import '../../features/trading/presentation/ticket_args.dart';
import '../../features/watchlist/data/repositories/watchlist_repository_impl.dart';
import '../../features/watchlist/domain/repositories/watchlist_repository.dart';
import '../../features/watchlist/domain/usecases/watchlist_usecases.dart';
import '../../features/watchlist/presentation/bloc/watchlist_bloc.dart';
import '../config/app_config.dart';
import '../storage/key_value_store.dart';
import '../utils/money.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies(AppConfig config) async {
  // ---- Core ----
  sl.registerSingleton<AppConfig>(config);
  final prefs = await SharedPreferences.getInstance();
  final KeyValueStore store = SharedPrefsStore(prefs);
  sl.registerSingleton<KeyValueStore>(store);

  // ---- Repositories (singletons: they own the app's state) ----
  final market = MarketRepositoryImpl(MockMarketFeed(
    stocks: StockCatalog.stocks,
    ticksPerSecondPerStock: config.initialTicksPerSecondPerStock,
  ));
  sl.registerSingleton<MarketRepository>(market);

  final wallet = WalletRepositoryImpl(
    store: store,
    startingBalance: Money(config.startingBalancePaise),
  );
  final holdings = HoldingsRepositoryImpl(store);
  final orders = OrderRepositoryImpl(store);
  await Future.wait([wallet.load(), holdings.load(), orders.load()]);
  sl.registerSingleton<WalletRepository>(wallet);
  sl.registerSingleton<HoldingsRepository>(holdings);
  sl.registerSingleton<OrderRepository>(orders);

  sl.registerSingleton<WatchlistRepository>(WatchlistRepositoryImpl(
    store: store,
    allowedSymbols: StockCatalog.symbols,
  ));

  // ---- Use cases ----
  sl
    ..registerFactory(() => GetStocks(sl()))
    ..registerFactory(() => GetStock(sl()))
    ..registerFactory(() => GetQuote(sl()))
    ..registerFactory(() => WatchQuote(sl()))
    ..registerFactory(() => GetSnapshot(sl()))
    ..registerFactory(() => WatchSnapshots(sl()))
    ..registerFactory(() => SetTickRate(sl()))
    ..registerFactory(() => WatchHoldings(sl()))
    ..registerFactory(() => WatchBalance(sl()))
    ..registerFactory(() => WatchOrders(sl()))
    ..registerFactory(() => LoadWatchlists(sl()))
    ..registerFactory(() => CreateWatchlist(sl()))
    ..registerFactory(() => RenameWatchlist(sl()))
    ..registerFactory(() => DeleteWatchlist(sl()))
    ..registerFactory(() => AddSymbols(sl()))
    ..registerFactory(() => RemoveSymbol(sl()))
    ..registerFactory(() => ReorderSymbols(sl()))
    ..registerLazySingleton(() => PlaceOrder(
          market: sl(),
          wallet: sl(),
          holdings: sl(),
          orders: sl(),
        ));

  // ---- Blocs / Cubits (factories: one per screen/row) ----
  sl
    ..registerFactoryParam<QuoteCubit, String, void>(
      (symbol, _) => QuoteCubit(symbol: symbol, getQuote: sl(), watchQuote: sl()),
    )
    ..registerFactory(() => MarketBloc(
          getStocks: sl(),
          setTickRate: sl(),
          initialTickRate: sl<MarketRepository>().ticksPerSecondPerStock,
        ))
    ..registerFactory(() => WatchlistBloc(
          loadWatchlists: sl(),
          createWatchlist: sl(),
          renameWatchlist: sl(),
          deleteWatchlist: sl(),
          addSymbols: sl(),
          removeSymbol: sl(),
          reorderSymbols: sl(),
        ))
    ..registerFactory(() => HoldingsBloc(
          watchHoldings: sl(),
          watchSnapshots: sl(),
          getSnapshot: sl(),
        ))
    ..registerFactory(() => OrdersCubit(watchBalance: sl(), watchOrders: sl()))
    ..registerFactoryParam<TicketBloc, TicketArgs, void>(
      (args, _) => TicketBloc(
        symbol: args.symbol,
        side: args.side,
        getStock: sl(),
        getQuote: sl(),
        watchQuote: sl(),
        watchBalance: sl(),
        watchHoldings: sl(),
        placeOrder: sl(),
      ),
    );
}
