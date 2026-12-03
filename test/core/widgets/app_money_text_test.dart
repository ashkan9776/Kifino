import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/app/theme/app_theme.dart';
import 'package:kifino/core/utils/money.dart';
import 'package:kifino/core/widgets/app_money_text.dart';

void main() {
  Future<String> render(WidgetTester tester, Money money) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: AppMoneyText(
            money: money,
            usePersianDigits: false,
            includeSymbol: false,
          ),
        ),
      ),
    );
    return tester.widget<Text>(find.byType(Text)).data!;
  }

  // Regression: an overdrawn card / negative net worth rendered as a
  // positive amount because digits come from abs() and the default sign
  // mode added nothing back.
  testWidgets('a negative balance keeps its minus', (tester) async {
    expect(await render(tester, Money.fromMinor(-825000)), '-825,000');
  });

  testWidgets('positive and zero have no sign', (tester) async {
    expect(await render(tester, Money.fromMinor(825000)), '825,000');
    expect(await render(tester, const Money.zero()), '0');
  });
}
