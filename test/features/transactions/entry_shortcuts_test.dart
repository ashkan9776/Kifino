import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/core/utils/money.dart';
import 'package:kifino/features/transactions/domain/entities/transaction_entity.dart';
import 'package:kifino/features/transactions/domain/services/entry_defaults_service.dart';
import 'package:kifino/features/transactions/domain/services/recent_templates.dart';
import 'package:shared_preferences/shared_preferences.dart';

TransactionEntity _tx(
  String id, {
  TransactionType type = TransactionType.expense,
  int amount = 85000,
  String category = 'coffee',
  String account = 'card',
  String? dest,
  String? notes,
  int minutesAgo = 0,
  TransactionSource? source,
  bool deleted = false,
}) {
  final created = DateTime(
    2026,
    12,
    3,
    12,
  ).subtract(Duration(minutes: minutesAgo));
  return TransactionEntity(
    id: id,
    accountId: account,
    destinationAccountId: dest,
    categoryId: type == TransactionType.transfer ? null : category,
    amount: Money.fromMinor(amount),
    type: type,
    date: created,
    description: notes ?? category,
    notes: notes,
    createdAt: created,
    updatedAt: created,
    deletedAt: deleted ? created : null,
    source: source,
  );
}

void main() {
  group('recentTemplates', () {
    test('newest first, one per distinct entry', () {
      final result = recentTemplates([
        _tx('old-coffee', minutesAgo: 90),
        _tx('coffee', minutesAgo: 5),
        _tx('taxi', category: 'taxi', amount: 120000, minutesAgo: 30),
        _tx('salary', type: TransactionType.income, category: 'salary'),
      ], TransactionType.expense);
      expect(result.map((t) => t.id), ['coffee', 'taxi']);
    });

    test('skips module-owned and deleted rows, caps the list', () {
      final result = recentTemplates([
        _tx('installment', source: TransactionSource.installment),
        _tx('gone', amount: 1, deleted: true),
        for (var i = 0; i < 6; i++)
          _tx('e$i', amount: 1000 + i, minutesAgo: i + 1),
      ], TransactionType.expense);
      expect(result.map((t) => t.id), ['e0', 'e1', 'e2', 'e3']);
    });

    test('a different note makes a different shortcut', () {
      final result = recentTemplates([
        _tx('a', notes: 'کافه نادری', minutesAgo: 1),
        _tx('b', notes: 'استارباکس', minutesAgo: 2),
      ], TransactionType.expense);
      expect(result, hasLength(2));
    });
  });

  group('EntryDefaultsService', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('remembers account and a category per type', () async {
      final s = EntryDefaultsService(prefs, companyId: 'c1');
      await s.remember(_tx('1', account: 'cash', category: 'food'));
      await s.remember(
        _tx('2', type: TransactionType.income, category: 'salary'),
      );
      expect(s.lastAccountId, 'card');
      expect(s.lastCategoryId(TransactionType.expense), 'food');
      expect(s.lastCategoryId(TransactionType.income), 'salary');
    });

    test('transfers keep the destination, not a category', () async {
      final s = EntryDefaultsService(prefs, companyId: 'c1');
      await s.remember(_tx('1', category: 'food'));
      await s.remember(
        _tx('2', type: TransactionType.transfer, account: 'card', dest: 'cash'),
      );
      expect(s.lastDestinationAccountId, 'cash');
      expect(s.lastCategoryId(TransactionType.expense), 'food');
    });

    test('companies do not share defaults', () async {
      await EntryDefaultsService(
        prefs,
        companyId: 'c1',
      ).remember(_tx('1', account: 'cash'));
      expect(
        EntryDefaultsService(prefs, companyId: 'c2').lastAccountId,
        isNull,
      );
    });
  });
}
