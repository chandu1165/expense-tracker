import 'package:intl/intl.dart';

enum AppCurrency {
  inr('INR', '₹'),
  usd('USD', r'$'),
  eur('EUR', '€');

  const AppCurrency(this.code, this.symbol);

  final String code;
  final String symbol;
}

String formatMoney(double value, AppCurrency currency) {
  final formatter = NumberFormat.currency(
    symbol: currency.symbol,
    decimalDigits: value.truncateToDouble() == value ? 0 : 2,
  );
  return formatter.format(value);
}
