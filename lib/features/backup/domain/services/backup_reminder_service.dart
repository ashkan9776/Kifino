import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../notifications/domain/services/notification_service.dart';

/// Schedules the OS notification for [BackupReminderService]; a thin seam so
/// tests don't need the notifications plugin.
abstract interface class BackupReminderScheduler {
  Future<void> schedule(DateTime at);
  Future<void> cancel();
}

/// Kifino keeps everything on the phone, so a lost or broken phone loses
/// every record unless the user has a backup file somewhere else. This
/// remembers when the last backup was made (per company) and decides when
/// to remind the user:
///
/// - a card on the dashboard once a backup is [remindAfter] old (or there
///   has never been one) and there is real data to lose;
/// - an OS notification [notifyAfter] after the last backup, for people who
///   rarely open the app.
class BackupReminderService {
  final SharedPreferences _prefs;
  final String companyId;
  final BackupReminderScheduler? scheduler;
  final DateTime Function() _now;

  /// When a backup is overdue on the dashboard.
  static const remindAfter = Duration(days: 7);

  /// When the OS notification fires after the last backup.
  static const notifyAfter = Duration(days: 14);

  /// «Later» on the dashboard card hides it this long.
  static const snoozeFor = Duration(days: 3);

  /// Below this many transactions there's little to lose — no nagging.
  static const minTransactions = 5;

  /// Last backup time; `null` = never. Listen to refresh UI.
  final ValueNotifier<DateTime?> lastBackup;

  /// Bumped on snooze so listeners re-evaluate [shouldRemind].
  final ValueNotifier<DateTime?> snoozedUntil;

  BackupReminderService(
    this._prefs, {
    required this.companyId,
    this.scheduler,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       lastBackup = ValueNotifier(null),
       snoozedUntil = ValueNotifier(null) {
    lastBackup.value = _read(_lastKey);
    snoozedUntil.value = _read(_snoozeKey);
  }

  String get _lastKey => 'backup.last.$companyId';
  String get _snoozeKey => 'backup.snooze.$companyId';

  DateTime? _read(String key) {
    final ms = _prefs.getInt(key);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Whole days since the last backup, or `null` if there never was one.
  int? get daysSinceBackup {
    final last = lastBackup.value;
    if (last == null) return null;
    return _now().difference(last).inDays;
  }

  /// Whether the dashboard should show the «back up now» card.
  bool shouldRemind({required int transactionCount}) {
    if (transactionCount < minTransactions) return false;
    final now = _now();
    final snooze = snoozedUntil.value;
    if (snooze != null && now.isBefore(snooze)) return false;
    final last = lastBackup.value;
    return last == null || now.difference(last) >= remindAfter;
  }

  /// Call after a backup file was saved or sent somewhere.
  Future<void> markBackedUp() async {
    final now = _now();
    lastBackup.value = now;
    snoozedUntil.value = null;
    await _prefs.setInt(_lastKey, now.millisecondsSinceEpoch);
    await _prefs.remove(_snoozeKey);
    await _scheduleNext();
  }

  /// «Later»: hide the dashboard card for [snoozeFor].
  Future<void> snooze() async {
    final until = _now().add(snoozeFor);
    snoozedUntil.value = until;
    await _prefs.setInt(_snoozeKey, until.millisecondsSinceEpoch);
  }

  /// Keeps one OS reminder pending while there is data worth backing up.
  /// Safe to call on every start: it replaces the earlier one.
  Future<void> refreshScheduledReminder({required int transactionCount}) {
    if (transactionCount < minTransactions) {
      return scheduler?.cancel() ?? Future.value();
    }
    return _scheduleNext();
  }

  Future<void> _scheduleNext() async {
    final scheduler = this.scheduler;
    if (scheduler == null) return;
    await scheduler.schedule(nextNotificationTime());
  }

  /// [notifyAfter] past the last backup (or now, if there never was one),
  /// at 20:00 — but never sooner than 3 days away, so opening the app
  /// doesn't keep re-arming an overdue reminder for the next minute.
  @visibleForTesting
  DateTime nextNotificationTime() {
    final now = _now();
    final base = (lastBackup.value ?? now).add(notifyAfter);
    final earliest = now.add(snoozeFor);
    final day = base.isAfter(earliest) ? base : earliest;
    return DateTime(day.year, day.month, day.day, 20);
  }

  void dispose() {
    lastBackup.dispose();
    snoozedUntil.dispose();
  }
}

/// Delivers the backup reminder through the app's local notifications.
class NotificationBackupReminderScheduler implements BackupReminderScheduler {
  final NotificationService _notifications;
  final String companyId;

  NotificationBackupReminderScheduler(
    this._notifications, {
    required this.companyId,
  });

  String get _key => 'backup-reminder-$companyId';

  @override
  Future<void> schedule(DateTime at) => _notifications.scheduleSystemReminder(
    key: _key,
    title: 'وقت پشتیبان‌گیری است',
    body:
        'اطلاعات کیفینو فقط روی همین گوشی است. یک فایل پشتیبان بگیرید تا '
        'با خرابی یا گم شدن گوشی از دست نرود.',
    at: at,
  );

  @override
  Future<void> cancel() => _notifications.cancelSystemReminder(_key);
}
