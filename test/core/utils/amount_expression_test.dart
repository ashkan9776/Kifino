import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/core/utils/amount_expression.dart';

void main() {
  group('AmountExpression.evaluate', () {
    test('a plain number', () {
      expect(AmountExpression.evaluate('120000'), 120000);
      expect(AmountExpression.evaluate('120,000'), 120000);
    });

    test('sums with Persian digits and separators', () {
      expect(AmountExpression.evaluate('۱۲۰٬۰۰۰ + ۴۵٬۰۰۰'), 165000);
      expect(AmountExpression.evaluate('۱۲۰,۰۰۰+۴۵,۰۰۰'), 165000);
    });

    test('× and ÷ before + and −', () {
      expect(AmountExpression.evaluate('1000+3×85000'), 256000);
      expect(AmountExpression.evaluate('500000÷4−5000'), 120000);
      expect(AmountExpression.evaluate('10-2-3'), 5);
    });

    test('ASCII operators work too', () {
      expect(AmountExpression.evaluate('3*85000'), 255000);
      expect(AmountExpression.evaluate('100/3'), 33);
      expect(AmountExpression.evaluate('200-50'), 150);
    });

    test('a trailing operator is ignored (live preview)', () {
      expect(AmountExpression.evaluate('120000+'), 120000);
    });

    test('rounds divisions to a whole amount', () {
      expect(AmountExpression.evaluate('100÷6'), 17);
    });

    test('invalid input gives null', () {
      expect(AmountExpression.evaluate(''), isNull);
      expect(AmountExpression.evaluate('+5'), isNull);
      expect(AmountExpression.evaluate('5++5'), isNull);
      expect(AmountExpression.evaluate('5÷0'), isNull);
      expect(AmountExpression.evaluate('abc'), isNull);
    });

    test('hasOperator', () {
      expect(AmountExpression.hasOperator('120,000'), isFalse);
      expect(AmountExpression.hasOperator('1+2'), isTrue);
    });
  });
}
