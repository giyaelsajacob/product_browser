/// Small, dependency-free formatting helpers used across the UI.
String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

String formatPercent(double value) {
  final rounded = value.roundToDouble() == value
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$rounded%';
}

/// `"mens-shirts"` -> `"Mens Shirts"`.
String humanize(String value) => value
    .split(RegExp(r'[-_\s]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatNumber(double value) =>
    value.roundToDouble() == value ? value.toStringAsFixed(0) : '$value';
