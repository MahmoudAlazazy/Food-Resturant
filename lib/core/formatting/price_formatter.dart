import '../constants/app_strings.dart';

/// Formats an amount of Algerian dinars the way the reference design does.
String formatDzd(int amount) {
  final String digits = amount.toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '${buffer.toString()} ${AppStrings.currency}';
}

/// Formats a review count as the compact label used on cards: 980, 1.1K, 2.3K.
String formatCompactCount(int count) {
  if (count < 1000) {
    return count.toString();
  }
  final double thousands = count / 1000;
  final String text = thousands.toStringAsFixed(1);
  return text.endsWith('.0') ? '${text.substring(0, text.length - 2)}K' : '${text}K';
}

/// Formats a delivery window such as 20-30 min.
String formatDeliveryWindow(int min, int max) => '$min\u2013$max min';
