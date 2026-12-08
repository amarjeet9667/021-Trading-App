// Central route table and navigation helpers.
import 'package:flutter/material.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/trading/domain/entities/order.dart';
import '../../features/trading/presentation/pages/confirmation_page.dart';
import '../../features/trading/presentation/pages/ticket_page.dart';
import '../../features/trading/presentation/ticket_args.dart';
import '../constants/app_constants.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.ticket:
        final args = settings.arguments as TicketArgs;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TicketPage(args: args),
        );
      case AppRoutes.confirmation:
        final order = settings.arguments as Order;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ConfirmationPage(order: order),
        );
      case AppRoutes.home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomePage(),
        );
    }
  }

  /// Opens the Buy/Sell ticket pre-filled with [symbol].
  static void openTicket(BuildContext context, String symbol,
      {OrderSide side = OrderSide.buy}) {
    Navigator.pushNamed(
      context,
      AppRoutes.ticket,
      arguments: TicketArgs(symbol: symbol, side: side),
    );
  }
}
