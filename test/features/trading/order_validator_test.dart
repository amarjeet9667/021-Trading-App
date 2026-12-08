import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/utils/money.dart';
import 'package:trading_app/features/trading/domain/entities/order.dart';
import 'package:trading_app/features/trading/domain/services/order_validator.dart';

OrderValidation check(String qty,
        {OrderSide side = OrderSide.buy, int held = 0, int balance = 1000000}) =>
    OrderValidator.validate(
      rawQuantity: qty,
      side: side,
      ltp: const Money(100000), // Rs 1,000.00
      balance: Money(balance), // Rs 10,000.00 default
      heldQuantity: held,
    );

void main() {
  test('rejects zero, negative and fractional quantities', () {
    expect(check('0').error, isNotNull);
    expect(check('-3').error, isNotNull);
    expect(check('1.5').error, isNotNull);
    expect(check('abc').error, isNotNull);
  });

  test('empty input is neither valid nor an error', () {
    final r = check('');
    expect(r.error, isNull);
    expect(r.isValid, isFalse);
  });

  test('buy blocked when value exceeds balance', () {
    expect(check('11').error, contains('Insufficient'));
    expect(check('10').isValid, isTrue);
  });

  test('sell blocked when quantity exceeds holdings', () {
    expect(check('5', side: OrderSide.sell, held: 3).error, contains('only hold 3'));
    expect(check('3', side: OrderSide.sell, held: 3).isValid, isTrue);
    expect(check('1', side: OrderSide.sell).error, contains('do not hold'));
  });
}
