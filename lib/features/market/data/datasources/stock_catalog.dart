// The 10 supported stocks with realistic starting prices.
import '../../../../core/utils/money.dart';
import '../../domain/entities/stock.dart';

abstract final class StockCatalog {
  static const List<Stock> stocks = [
    Stock(symbol: 'RELIANCE', name: 'Reliance Industries', basePrice: Money(294550)),
    Stock(symbol: 'TCS', name: 'Tata Consultancy Services', basePrice: Money(412025)),
    Stock(symbol: 'INFY', name: 'Infosys', basePrice: Money(186540)),
    Stock(symbol: 'HDFCBANK', name: 'HDFC Bank', basePrice: Money(171230)),
    Stock(symbol: 'ICICIBANK', name: 'ICICI Bank', basePrice: Money(124875)),
    Stock(symbol: 'SBIN', name: 'State Bank of India', basePrice: Money(81260)),
    Stock(symbol: 'ITC', name: 'ITC Limited', basePrice: Money(46815)),
    Stock(symbol: 'LT', name: 'Larsen & Toubro', basePrice: Money(361090)),
    Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', basePrice: Money(158445)),
    Stock(symbol: 'AXISBANK', name: 'Axis Bank', basePrice: Money(117620)),
  ];

  static final Map<String, Stock> _index = {
    for (final s in stocks) s.symbol: s,
  };

  static Stock? bySymbol(String symbol) => _index[symbol];

  static Set<String> get symbols => _index.keys.toSet();
}
