// App shell: bottom navigation between the four main screens.
import 'package:flutter/material.dart';

import '../../../holdings/presentation/pages/holdings_page.dart';
import '../../../market/presentation/pages/market_page.dart';
import '../../../trading/presentation/pages/orders_page.dart';
import '../../../watchlist/presentation/pages/watchlist_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's state (scroll, selected watchlist).
      body: IndexedStack(
        index: _index,
        children: const [
          MarketPage(),
          WatchlistPage(),
          HoldingsPage(),
          OrdersPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Market'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), label: 'Watchlist'),
          NavigationDestination(icon: Icon(Icons.pie_chart_outline), label: 'Holdings'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
        ],
      ),
    );
  }
}
