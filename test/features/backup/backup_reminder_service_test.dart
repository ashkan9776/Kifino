import 'package:flutter_test/flutter_test.dart';
import 'package:kifino/features/backup/domain/services/backup_reminder_service.dart';
import 'package:kifino/features/backup/presentation/widgets/last_backup_label.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeScheduler implements BackupReminderScheduler {
  final scheduled = <DateTime>[];
  int cancels = 0;

  @override
  Future<void> schedule(DateTime at) async => scheduled.add(at);

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  late SharedPreferences prefs;
  late DateTime now;
  late _FakeScheduler scheduler;

  BackupReminderService make({String company = 'c1'}) => BackupReminderService(
    prefs,
    companyId: company,
    scheduler: scheduler,
    now: () => now,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime(2026, 12, 3, 10);
    scheduler = _FakeScheduler();
  });

  test('no reminder for a near-empty app', () {
    final s = make();
    expect(s.shouldRemind(transactionCount: 2), isFalse);
    expect(s.shouldRemind(transactionCount: 5), isTrue); // never backed up
  });

  test('reminds again a week after the last backup', () async {
    final s = make();
    await s.markBackedUp();
    expect(s.lastBackup.value, now);
    expect(s.shouldRemind(transactionCount: 50), isFalse);

    now = now.add(const Duration(days: 6));
    expect(s.shouldRemind(transactionCount: 50), isFalse);
    now = now.add(const Duration(days: 1));
    expect(s.shouldRemind(transactionCount: 50), isTrue);
    expect(s.daysSinceBackup, 7);
  });

  test('«later» hides the card for three days', () async {
    final s = make();
    await s.snooze();
    expect(s.shouldRemind(transactionCount: 50), isFalse);
    now = now.add(const Duration(days: 3));
    expect(s.shouldRemind(transactionCount: 50), isTrue);
  });

  test('survives a restart and is kept per company', () async {
    await make().markBackedUp();
    expect(make().lastBackup.value, now);
    expect(make(company: 'other').lastBackup.value, isNull);
  });

  test('a backup re-arms the notification two weeks out, at 20:00', () async {
    await make().markBackedUp();
    expect(scheduler.scheduled.single, DateTime(2026, 12, 17, 20));
  });

  test('an overdue reminder is pushed at least three days out', () async {
    final s = make();
    await s.markBackedUp();
    now = now.add(const Duration(days: 30));
    await s.refreshScheduledReminder(transactionCount: 50);
    expect(scheduler.scheduled.last, DateTime(2027, 1, 5, 20));
  });

  test('no data, no notification', () async {
    await make().refreshScheduledReminder(transactionCount: 0);
    expect(scheduler.scheduled, isEmpty);
    expect(scheduler.cancels, 1);
  });

  group('lastBackupLabel', () {
    final today = DateTime(2026, 12, 3, 9);
    test('never / today / yesterday / days ago', () {
      expect(lastBackupLabel(null, now: today), 'هنوز پشتیبان نگرفته‌اید');
      expect(
        lastBackupLabel(DateTime(2026, 12, 3, 1), now: today),
        'آخرین پشتیبان: امروز',
      );
      expect(
        lastBackupLabel(DateTime(2026, 12, 2, 23), now: today),
        'آخرین پشتیبان: دیروز',
      );
      expect(
        lastBackupLabel(DateTime(2026, 11, 21), now: today),
        'آخرین پشتیبان: ۱۲ روز پیش',
      );
    });
  });
}
