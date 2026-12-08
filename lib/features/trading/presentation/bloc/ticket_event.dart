part of 'ticket_bloc.dart';

sealed class TicketEvent extends Equatable {
  const TicketEvent();
  @override
  List<Object?> get props => const [];
}

class SideChanged extends TicketEvent {
  const SideChanged(this.side);
  final OrderSide side;
  @override
  List<Object?> get props => [side];
}

class QuantityChanged extends TicketEvent {
  const QuantityChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

class OrderSubmitted extends TicketEvent {
  const OrderSubmitted();
}

class _QuoteUpdated extends TicketEvent {
  const _QuoteUpdated(this.quote);
  final Quote quote;
  @override
  List<Object?> get props => [quote];
}

class _BalanceUpdated extends TicketEvent {
  const _BalanceUpdated(this.balance);
  final Money balance;
  @override
  List<Object?> get props => [balance];
}

class _HeldUpdated extends TicketEvent {
  const _HeldUpdated(this.quantity);
  final int quantity;
  @override
  List<Object?> get props => [quantity];
}
