import 'package:intl/intl.dart';

String formatPrice(double amount, String currency) {
  final symbol = switch (currency.toUpperCase()) {
    'USD' => '\$',
    'EUR' => '€',
    'GBP' => '£',
    'ETB' => 'ETB ',
    'KES' => 'KSh ',
    'NGN' => '₦',
    'AED' => 'AED ',
    _ => '$currency ',
  };
  final decimals = amount % 1 == 0 ? 0 : 2;
  return NumberFormat.currency(
    symbol: symbol,
    decimalDigits: decimals,
  ).format(amount);
}

String formatTimeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime.toLocal());
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
  return DateFormat.yMMMd().format(dateTime.toLocal());
}

String formatCondition(String condition) {
  return switch (condition) {
    'new' => 'New',
    'like_new' => 'Like New',
    _ => 'Used',
  };
}

int responsiveGridColumns(double width) {
  if (width >= 1200) return 5;
  if (width >= 900) return 4;
  if (width >= 600) return 3;
  return 2;
}
