import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/utils/money.dart';

void main() {
  test('formats with Indian grouping', () {
    expect(const Money(123456780).format(), '\u20B912,34,567.80');
    expect(const Money(5).format(), '\u20B90.05');
  });

  test('signed formatting', () {
    expect(const Money(-1050).format(showSign: true), '-\u20B910.50');
    expect(const Money(1050).format(showSign: true), '+\u20B910.50');
  });

  test('integer maths has no floating point drift', () {
    // 0.1 + 0.2 style trap, in paise.
    expect((const Money(10) + const Money(20)).paise, 30);
    expect(const Money(294555).times(3).paise, 883665);
  });

  test('rounds half away from zero', () {
    expect(const Money(5).dividedBy(2).paise, 3);
    expect(const Money(-5).dividedBy(2).paise, -3);
  });
}
