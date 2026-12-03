import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/core/utils/money.dart';
import 'package:kifino/core/widgets/app_amount_field.dart';

/// Regression test for the quick-amount chips bug: external changes via
/// [ValueNotifier] must appear inside the field (chips previously updated
/// only the page variable and the field stayed empty).
void main() {
  late ValueNotifier<int> amountNotifier;

  Future<void> pumpField(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAmountField(
            currency: Currency.toman,
            amountNotifier: amountNotifier,
            onAmountMinorChanged: (_) {},
            autoFocus: false,
            usePersianDigits: false,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() {
    amountNotifier = ValueNotifier<int>(0);
  });

  testWidgets('chip-style external increment fills the field', (tester) async {
    await pumpField(tester);

    // Simulate a quick chip: +50,000
    amountNotifier.value += 50000;
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, equals('50,000'));

    // Another chip: +100,000 → cumulative 150,000
    amountNotifier.value += 100000;
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      equals('150,000'),
    );
  });

  testWidgets('typing pushes back into the notifier (two-way sync)', (
    tester,
  ) async {
    await pumpField(tester);

    await tester.enterText(find.byType(TextField), '2,500');
    await tester.pump();

    expect(amountNotifier.value, equals(2500));
  });

  testWidgets('external set to zero clears the field', (tester) async {
    amountNotifier.value = 120000;
    await pumpField(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      equals('120,000'),
    );

    amountNotifier.value = 0;
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      equals('0'), // zero renders like typing 0
    );
  });

  // Regression: opening the editor with an existing amount (edit mode) and
  // locale-driven digits read Localizations in initState and threw
  // "dependOnInheritedWidgetOfExactType … was called before initState()".
  testWidgets('prefills from the locale without throwing (edit mode)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: AppAmountField(
            currency: Currency.toman,
            initialAmountMinor: 385000,
            onAmountMinorChanged: (_) {},
            autoFocus: false,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      equals('۳۸۵,۰۰۰'),
    );
  });

  testWidgets('calculator fills the field with the sum', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    var reported = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAmountField(
            currency: Currency.toman,
            initialAmountMinor: 120000,
            amountNotifier: amountNotifier..value = 120000,
            onAmountMinorChanged: (v) => reported = v,
            autoFocus: false,
            usePersianDigits: false,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('amount-calculator')));
    await tester.pumpAndSettle();

    // 120000 + 45 000
    for (final key in ['+', '4', '5', '000']) {
      await tester.tap(find.byKey(Key('calc-$key')));
      await tester.pump();
    }
    expect(
      tester.widget<Text>(find.byKey(const Key('calculator-result'))).data,
      '165,000',
    );

    await tester.tap(find.text('Use this amount'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '165,000',
    );
    expect(amountNotifier.value, 165000);
    expect(reported, 165000);
  });

  testWidgets('no calculator button on a locked field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAmountField(
            currency: Currency.toman,
            onAmountMinorChanged: (_) {},
            autoFocus: false,
            enabled: false,
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('amount-calculator')), findsNothing);
  });
}
