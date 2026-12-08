// Money stored as integer paise: no floating point drift in any calculation.
import 'package:equatable/equatable.dart';

class Money extends Equatable implements Comparable<Money> {
  const Money(this.paise);

  static const Money zero = Money(0);

  final int paise;

  Money operator +(Money o) => Money(paise + o.paise);
  Money operator -(Money o) => Money(paise - o.paise);
  bool operator >(Money o) => paise > o.paise;
  bool operator <(Money o) => paise < o.paise;

  Money times(int quantity) => Money(paise * quantity);

  /// Integer division rounded half away from zero.
  Money dividedBy(int divisor) => Money(roundedDiv(paise, divisor));

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;

  /// Percentage of [base]. Display only (never feed it back into maths).
  double percentOf(Money base) => base.isZero ? 0 : paise * 100 / base.paise;

  /// Indian grouping, e.g. Rs 12,34,567.80
  String format({bool showSign = false}) {
    final abs = paise.abs();
    final whole = _groupIndian(abs ~/ 100);
    final fraction = (abs % 100).toString().padLeft(2, '0');
    final sign = paise < 0 ? '-' : (showSign && paise > 0 ? '+' : '');
    return '$sign\u20B9$whole.$fraction';
  }

  static int roundedDiv(int numerator, int divisor) {
    final negative = (numerator < 0) != (divisor < 0);
    final n = numerator.abs();
    final d = divisor.abs();
    final q = (n * 2 + d) ~/ (2 * d);
    return negative ? -q : q;
  }

  static String _groupIndian(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$last3';
  }

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object?> get props => [paise];
}
