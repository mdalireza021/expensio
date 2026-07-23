import 'package:intl/intl.dart';

class Currency {
  final String name;
  final String code;
  final String symbol;
  final String locale;

  const Currency({
    required this.name,
    required this.code,
    required this.symbol,
    required this.locale,
  });
}

class CurrencyFormatter {
  // Centralized default currency
  static const Currency defaultCurrency = Currency(
    name: 'Bangladeshi Taka',
    code: 'BDT',
    symbol: '৳',
    locale: 'bn_BD',
  );

  static const List<Currency> supportedCurrencies = [
    defaultCurrency,
    Currency(name: 'US Dollar', code: 'USD', symbol: '\$', locale: 'en_US'),
    Currency(name: 'Euro', code: 'EUR', symbol: '€', locale: 'de_DE'),
    Currency(name: 'British Pound', code: 'GBP', symbol: '£', locale: 'en_GB'),
    Currency(name: 'Indian Rupee', code: 'INR', symbol: '₹', locale: 'en_IN'),
    Currency(name: 'UAE Dirham', code: 'AED', symbol: 'د.إ', locale: 'ar_AE'),
    Currency(name: 'Singapore Dollar', code: 'SGD', symbol: 'S\$', locale: 'en_SG'),
    Currency(name: 'Malaysian Ringgit', code: 'MYR', symbol: 'RM', locale: 'ms_MY'),
  ];

  /// Formats the given [amount] with proper thousands separators and decimal points.
  /// If the amount has a non-zero decimal part or [forceDecimals] is true, it displays 2 decimal places.
  /// Otherwise, it displays as an integer with no decimals.
  /// Format examples: BDT -> "৳ 1,250" or "৳ 10,550.75"
  static String format(double amount, {Currency currency = defaultCurrency, bool forceDecimals = false}) {
    final hasDecimal = (amount - amount.truncateToDouble()).abs() > 0.0001;
    final int decimalDigits = (hasDecimal || forceDecimals) ? 2 : 0;
    
    // We use 'en_US' standard number groupings with English numerals to render values like "৳ 1,250" and "৳ 10,550.75".
    final formatter = NumberFormat.currency(
      symbol: '${currency.symbol} ',
      decimalDigits: decimalDigits,
      locale: 'en_US',
    );
    
    return formatter.format(amount);
  }
}
