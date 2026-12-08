// Pure functions: build live rows, sort them, and aggregate the summary.
// The summary is derived from the SAME rows, so it always equals their sum.
import '../../../../core/utils/money.dart';
import '../../../market/domain/entities/quote.dart';
import '../entities/holding.dart';
import '../entities/holding_view.dart';

abstract final class PortfolioCalculator {
  static List<HoldingView> buildViews(
    List<Holding> holdings,
    Map<String, Quote> quotes,
  ) {
    return [
      for (final h in holdings)
        // Falls back to avg cost if a quote were ever missing.
        HoldingView(holding: h, ltp: quotes[h.symbol]?.ltp ?? h.avgCost),
    ];
  }

  static List<HoldingView> sort(List<HoldingView> views, HoldingSort sort) {
    final sorted = [...views];
    int bySymbol(HoldingView a, HoldingView b) =>
        a.holding.symbol.compareTo(b.holding.symbol);
    switch (sort) {
      case HoldingSort.pnl: // Highest P&L first.
        sorted.sort((a, b) {
          final c = b.pnl.compareTo(a.pnl);
          return c != 0 ? c : bySymbol(a, b);
        });
      case HoldingSort.value: // Largest position first.
        sorted.sort((a, b) {
          final c = b.currentValue.compareTo(a.currentValue);
          return c != 0 ? c : bySymbol(a, b);
        });
      case HoldingSort.symbol:
        sorted.sort(bySymbol);
    }
    return sorted;
  }

  static PortfolioSummary summarize(List<HoldingView> views) {
    var invested = Money.zero;
    var current = Money.zero;
    for (final v in views) {
      invested += v.holding.invested;
      current += v.currentValue;
    }
    return PortfolioSummary(invested: invested, currentValue: current);
  }
}
