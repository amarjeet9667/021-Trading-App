// Route arguments for the Buy/Sell ticket.
import '../domain/entities/order.dart';

class TicketArgs {
  const TicketArgs({required this.symbol, this.side = OrderSide.buy});

  final String symbol;
  final OrderSide side;
}
