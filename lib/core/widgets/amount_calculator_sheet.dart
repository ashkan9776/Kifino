import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../utils/amount_expression.dart';
import '../utils/persian_input.dart';
import 'app_bottom_sheet.dart';
import 'app_button.dart';

/// Opens a small calculator for an amount field («۱۲۰٬۰۰۰ + ۴۵٬۰۰۰»).
/// Returns the result in the field's units, or `null` if dismissed.
Future<int?> showAmountCalculator(
  BuildContext context, {
  int initial = 0,
  String? currencyLabel,
}) {
  return showAppModalSheet<int>(
    context: context,
    builder: (_) =>
        AmountCalculator(initial: initial, currencyLabel: currencyLabel),
  );
}

/// The calculator body (public for tests).
class AmountCalculator extends StatefulWidget {
  final int initial;
  final String? currencyLabel;

  const AmountCalculator({super.key, this.initial = 0, this.currencyLabel});

  @override
  State<AmountCalculator> createState() => _AmountCalculatorState();
}

class _AmountCalculatorState extends State<AmountCalculator> {
  /// Canonical expression: Latin digits and the operators + − × ÷.
  late String _expr = widget.initial > 0 ? '${widget.initial}' : '';

  bool get _fa => isFaLocale(context);

  int? get _result => AmountExpression.evaluate(_expr);

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      final endsWithOp =
          _expr.isNotEmpty &&
          AmountExpression.operators.contains(_expr[_expr.length - 1]);
      if (AmountExpression.operators.contains(key)) {
        if (_expr.isEmpty) return;
        // A second operator replaces the first instead of breaking the sum.
        _expr = endsWithOp
            ? _expr.substring(0, _expr.length - 1) + key
            : _expr + key;
      } else {
        // Keep each number to a sane length (13 digits ≈ 10 trillion).
        final current = _expr.split(RegExp('[+−×÷]')).last;
        if (current.length + key.length > 13) return;
        if (current == '0') _expr = _expr.substring(0, _expr.length - 1);
        if (key == '000' && (current.isEmpty || current == '0')) return;
        _expr += key;
      }
    });
  }

  void _backspace() {
    if (_expr.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _expr = _expr.substring(0, _expr.length - 1));
  }

  void _clear() {
    HapticFeedback.lightImpact();
    setState(() => _expr = '');
  }

  String _pretty(String expr) {
    final out = StringBuffer();
    final number = StringBuffer();
    void flush() {
      if (number.isEmpty) return;
      out.write(formatNumberWithSeparators(number.toString(), toPersian: _fa));
      number.clear();
    }

    for (final ch in expr.split('')) {
      if (AmountExpression.operators.contains(ch)) {
        flush();
        out.write(' $ch ');
      } else {
        number.write(ch);
      }
    }
    flush();
    return out.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final result = _result;
    final hasOp = AmountExpression.hasOperator(_expr);
    final resultLabel = result == null
        ? (_fa ? '—' : '—')
        : formatNumberWithSeparators(result.abs(), toPersian: _fa);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _fa ? 'ماشین‌حساب مبلغ' : 'Amount calculator',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              TextButton(
                onPressed: _expr.isEmpty ? null : _clear,
                child: Text(_fa ? 'پاک کردن' : 'Clear'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Sums read left-to-right in every locale, like a real calculator.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightSurfaceVariant,
                borderRadius: AppSpacing.borderRadiusLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 22,
                    child: Text(
                      hasOp ? _pretty(_expr) : '',
                      key: const Key('calculator-expression'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: secondary,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _expr.isEmpty
                          ? (_fa ? '۰' : '0')
                          : (hasOp ? resultLabel : _pretty(_expr)),
                      key: const Key('calculator-result'),
                      style: AppTypography.displayLarge.copyWith(
                        fontSize: 34,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                  if (widget.currencyLabel != null)
                    Text(
                      widget.currencyLabel!,
                      style: AppTypography.labelMedium.copyWith(
                        color: secondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                for (final row in const [
                  ['7', '8', '9', '÷'],
                  ['4', '5', '6', '×'],
                  ['1', '2', '3', '−'],
                  ['000', '0', '⌫', '+'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        for (final (i, key) in row.indexed) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.sm),
                          Expanded(child: _key(key)),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: _fa ? 'ثبت این مبلغ' : 'Use this amount',
            icon: const Icon(Icons.check_rounded, size: 20),
            onPressed: result == null || result < 0
                ? null
                : () => Navigator.pop(context, result),
          ),
        ],
      ),
    );
  }

  Widget _key(String key) {
    final theme = Theme.of(context);
    final isOp = AmountExpression.operators.contains(key);
    final isBack = key == '⌫';
    final label = isOp || isBack
        ? key
        : (_fa ? formatNumberWithSeparators(key, toPersian: true) : key);
    final semantic = switch (key) {
      '+' => _fa ? 'به‌علاوه' : 'plus',
      '−' => _fa ? 'منها' : 'minus',
      '×' => _fa ? 'ضرب' : 'times',
      '÷' => _fa ? 'تقسیم' : 'divided by',
      '⌫' => _fa ? 'پاک کردن یک رقم' : 'backspace',
      _ => label,
    };
    final tone = isOp ? theme.colorScheme.primary : theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      label: semantic,
      excludeSemantics: true,
      child: SizedBox(
        height: 52,
        child: Material(
          color: isOp
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: AppSpacing.borderRadiusMd,
          child: InkWell(
            key: Key('calc-$key'),
            borderRadius: AppSpacing.borderRadiusMd,
            onTap: isBack ? _backspace : () => _press(key),
            onLongPress: isBack ? _clear : null,
            child: Center(
              child: isBack
                  ? Icon(Icons.backspace_outlined, size: 20, color: tone)
                  : Text(
                      label,
                      style: AppTypography.titleLarge.copyWith(
                        color: tone,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
