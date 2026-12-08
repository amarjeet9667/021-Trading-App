// Display helpers shared across features.

abstract final class Formatters {
  static String percent(double value, {bool showSign = true}) {
    final rounded = double.parse(value.toStringAsFixed(2));
    final sign = rounded > 0 && showSign ? '+' : (rounded < 0 ? '-' : '');
    return '$sign${rounded.abs().toStringAsFixed(2)}%';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String dateTime(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)} ${_months[d.month - 1]} ${d.year}, ${two(d.hour)}:${two(d.minute)}';
  }
}
