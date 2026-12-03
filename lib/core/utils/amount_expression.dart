import 'text_normalizer.dart';

/// Tiny arithmetic for money input: `120,000 + 45,000`, `3 × 85000`,
/// `500000 ÷ 4`. Whole numbers only (amounts are already in minor units),
/// with the usual precedence (× ÷ before + −).
///
/// Accepts Persian/Arabic digits, thousands separators and both the
/// typographic (× ÷ −) and ASCII (* / -) operators. A trailing operator is
/// ignored so the live preview works while the user is still typing.
abstract final class AmountExpression {
  static const operators = {'+', '−', '×', '÷'};

  /// The value of [input], rounded to a whole number, or `null` when it
  /// isn't a valid expression (or divides by zero).
  static int? evaluate(String input) {
    final tokens = _tokenize(input);
    if (tokens == null || tokens.isEmpty) return null;
    if (tokens.last is String) tokens.removeLast();
    if (tokens.isEmpty || tokens.first is String) return null;

    // Pass 1: × and ÷ fold into the running term.
    final terms = <double>[];
    final signs = <String>[];
    var term = (tokens.first as int).toDouble();
    for (var i = 1; i + 1 < tokens.length; i += 2) {
      final op = tokens[i] as String;
      final rhs = (tokens[i + 1] as int).toDouble();
      switch (op) {
        case '×':
          term *= rhs;
        case '÷':
          if (rhs == 0) return null;
          term /= rhs;
        default:
          terms.add(term);
          signs.add(op);
          term = rhs;
      }
    }
    terms.add(term);

    // Pass 2: + and −, left to right.
    var total = terms.first;
    for (var i = 0; i < signs.length; i++) {
      total = signs[i] == '+' ? total + terms[i + 1] : total - terms[i + 1];
    }
    if (total.isNaN || total.isInfinite) return null;
    return total.round();
  }

  /// Whether [input] contains an operator (i.e. it's more than one number).
  static bool hasOperator(String input) =>
      _normalize(input).split('').any(operators.contains);

  /// Alternating `int, String, int, …` or `null` on a malformed input.
  static List<Object>? _tokenize(String input) {
    final s = _normalize(input);
    final tokens = <Object>[];
    final digits = StringBuffer();

    void flush() {
      if (digits.isEmpty) return;
      tokens.add(int.parse(digits.toString()));
      digits.clear();
    }

    for (final ch in s.split('')) {
      if (_isDigit(ch)) {
        digits.write(ch);
      } else if (operators.contains(ch)) {
        flush();
        // Two operators in a row, or a leading one: not an amount.
        if (tokens.isEmpty || tokens.last is String) return null;
        tokens.add(ch);
      } else {
        return null;
      }
    }
    flush();
    return tokens;
  }

  static String _normalize(String input) =>
      TextNormalizer.toLatinDigits(input)
          .replaceAll(RegExp(r'[\s,،٬]'), '')
          .replaceAll('*', '×')
          .replaceAll('x', '×')
          .replaceAll('/', '÷')
          .replaceAll('-', '−');

  static bool _isDigit(String ch) {
    final c = ch.codeUnitAt(0);
    return c >= 0x30 && c <= 0x39;
  }
}
