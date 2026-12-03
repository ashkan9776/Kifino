import '../../domain/entities/transaction_entity.dart';

/// What `/transaction/new` should start from, passed as the route `extra`.
/// (A bare `String` type or a `TransactionEntity` to edit still work.)
class NewTransactionArgs {
  /// 'income' | 'expense' | 'transfer'.
  final String? type;

  /// «ثبت دوباره»: a past transaction to copy (dated today, new id).
  final TransactionEntity? template;

  /// Text shared into the app (e.g. a bank SMS) to parse into the form.
  final String? sharedText;

  const NewTransactionArgs({this.type, this.template, this.sharedText});
}
