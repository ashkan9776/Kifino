import 'package:shared_preferences/shared_preferences.dart';

import '../entities/transaction_entity.dart';

/// Remembers what the user picked last time on the «new transaction» form
/// (per company), so the next entry starts there instead of at the first
/// account and first category every time.
class EntryDefaultsService {
  final SharedPreferences _prefs;
  final String companyId;

  const EntryDefaultsService(this._prefs, {required this.companyId});

  String _k(String name) => 'entry.$companyId.$name';

  String? get lastAccountId => _prefs.getString(_k('account'));

  String? get lastDestinationAccountId => _prefs.getString(_k('dest'));

  /// Last category used for [type] (expense and income are kept apart).
  String? lastCategoryId(TransactionType type) =>
      _prefs.getString(_k('category.${type.name}'));

  /// Call after a new transaction is saved.
  Future<void> remember(TransactionEntity tx) async {
    await _prefs.setString(_k('account'), tx.accountId);
    final dest = tx.destinationAccountId;
    if (tx.type == TransactionType.transfer && dest != null) {
      await _prefs.setString(_k('dest'), dest);
    }
    final category = tx.categoryId;
    if (category != null && tx.type != TransactionType.transfer) {
      await _prefs.setString(_k('category.${tx.type.name}'), category);
    }
  }
}
