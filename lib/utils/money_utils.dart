import 'package:intl/intl.dart';

/// Currency formatting helpers for USD and KHR displays.
class MoneyUtils {
  MoneyUtils._();

  static final NumberFormat _usdFormatter = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static String formatUsd(num amount) => _usdFormatter.format(amount);

  static String formatUsdCompact(num amount) {
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toInt()}';
    }
    return _usdFormatter.format(amount);
  }
}
