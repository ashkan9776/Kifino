import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/core/design_system/fx/aurora.dart';
import 'package:kifino/core/design_system/fx/entrance.dart';
import 'package:kifino/core/design_system/fx/pressable.dart';
import 'package:kifino/core/design_system/fx/tilt_3d.dart';
import 'package:kifino/core/utils/money.dart';
import 'package:kifino/core/widgets/wallet_card.dart';
import 'package:kifino/features/accounts/domain/entities/account_entity.dart';

Matrix4 _tiltMatrix(WidgetTester tester) => tester
    .widget<Transform>(
      find
          .descendant(of: find.byType(Tilt3D), matching: find.byType(Transform))
          .first,
    )
    .transform;

AccountEntity _account(String id, AccountType type, int balance) {
  final now = DateTime(2026, 12, 3);
  return AccountEntity(
    id: id,
    name: 'حساب $id',
    type: type,
    currency: Currency.toman,
    initialBalance: Money.fromMinor(balance),
    currentBalance: Money.fromMinor(balance),
    cardNumberLastFour: '4218',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  Widget host(Widget child, {bool reduce = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('Tilt3D leans toward the finger and settles back', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 300,
          height: 200,
          child: Tilt3D(
            idleFloat: false,
            child: ColoredBox(color: Colors.teal),
          ),
        ),
      ),
    );
    expect(_tiltMatrix(tester).getRotation().isIdentity(), isTrue);

    final gesture = await tester.startGesture(
      tester.getTopLeft(find.byType(Tilt3D)) + const Offset(290, 10),
    );
    await tester.pump();
    expect(_tiltMatrix(tester).getRotation().isIdentity(), isFalse);

    await gesture.up();
    await tester.pumpAndSettle();
    final m = _tiltMatrix(tester);
    expect(m.entry(0, 2).abs() + m.entry(1, 2).abs(), lessThan(0.002));
  });

  testWidgets('reduced motion: no tilt, no ambient loops', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          height: 200,
          child: Tilt3D(
            child: AuroraBackground.brand(child: const SizedBox.expand()),
          ),
        ),
        reduce: true,
      ),
    );
    await tester.startGesture(
      tester.getTopLeft(find.byType(Tilt3D)) + const Offset(290, 10),
    );
    await tester.pump();
    expect(_tiltMatrix(tester).getRotation().isIdentity(), isTrue);
    // Nothing loops, so the tree settles.
    await tester.pumpAndSettle();
  });

  testWidgets('Entrance ends fully visible', (tester) async {
    await tester.pumpWidget(
      host(const Entrance(index: 3, child: Text('سلام'))),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });

  testWidgets('Pressable taps through', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(Pressable(onTap: () => taps++, child: const Text('x'))),
    );
    await tester.tap(find.text('x'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('WalletCard hides the balance and announces itself', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: WalletCard.fromAccount(
            _account('1', AccountType.savings, 48500000),
            hidden: true,
          ),
        ),
      ),
    );
    expect(find.text('••••••'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('حساب 1.*موجودی ••••••')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('WalletCarousel pages through accounts', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final tapped = <String>[];
    await tester.pumpWidget(
      host(
        WalletCarousel(
          accounts: [
            _account('1', AccountType.bankCard, 1000),
            _account('2', AccountType.cashWallet, 2000),
          ],
          onTap: (a) => tapped.add(a.id),
        ),
      ),
    );
    expect(find.byType(WalletCard), findsWidgets);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حساب 2').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tapped, isNotEmpty);
  });
}
