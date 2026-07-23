import 'package:flutter_test/flutter_test.dart';
import 'package:expensio/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter Tests', () {
    test('should format BDT integer amounts correctly (no decimals)', () {
      final res1 = CurrencyFormatter.format(1250);
      expect(res1, equals('৳ 1,250'));

      final res2 = CurrencyFormatter.format(5000);
      expect(res2, equals('৳ 5,000'));
    });

    test('should format BDT decimal amounts correctly (2 decimal places)', () {
      final res = CurrencyFormatter.format(10550.75);
      expect(res, equals('৳ 10,550.75'));
    });

    test('should force decimals when forceDecimals is true', () {
      final res = CurrencyFormatter.format(1250, forceDecimals: true);
      expect(res, equals('৳ 1,250.00'));
    });

    test('should format other supported currencies correctly (future-ready)', () {
      final usd = CurrencyFormatter.supportedCurrencies.firstWhere((c) => c.code == 'USD');
      final res1 = CurrencyFormatter.format(1250.50, currency: usd);
      expect(res1, equals('\$ 1,250.50'));

      final res2 = CurrencyFormatter.format(5000, currency: usd);
      expect(res2, equals('\$ 5,000'));
    });
  });
}
