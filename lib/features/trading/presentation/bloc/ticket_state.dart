part of 'ticket_bloc.dart';

enum TicketStatus { editing, submitting, success, failure }

class TicketState extends Equatable {
  const TicketState({
    required this.stock,
    required this.side,
    required this.quote,
    this.balance = Money.zero,
    this.heldQuantity = 0,
    this.quantityText = '',
    this.validation = const OrderValidation(),
    this.status = TicketStatus.editing,
    this.message = '',
    this.order,
  });

  final Stock stock;
  final OrderSide side;
  final Quote quote;
  final Money balance;
  final int heldQuantity;
  final String quantityText;
  final OrderValidation validation;
  final TicketStatus status;
  final String message;
  final Order? order;

  int? get quantity => validation.quantity;
  String? get error => validation.error;
  bool get canSubmit =>
      validation.isValid && status != TicketStatus.submitting;

  /// Projected value at the current LTP (updates with every tick).
  Money get orderValue => quote.ltp.times(quantity ?? 0);

  TicketState copyWith({
    OrderSide? side,
    Quote? quote,
    Money? balance,
    int? heldQuantity,
    String? quantityText,
    OrderValidation? validation,
    TicketStatus? status,
    String? message,
    Order? order,
  }) =>
      TicketState(
        stock: stock,
        side: side ?? this.side,
        quote: quote ?? this.quote,
        balance: balance ?? this.balance,
        heldQuantity: heldQuantity ?? this.heldQuantity,
        quantityText: quantityText ?? this.quantityText,
        validation: validation ?? this.validation,
        status: status ?? this.status,
        message: message ?? this.message,
        order: order ?? this.order,
      );

  @override
  List<Object?> get props => [
        stock, side, quote, balance, heldQuantity, quantityText,
        validation, status, message, order,
      ];
}
