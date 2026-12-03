import '../../../../core/utils/text_normalizer.dart';

/// «آخرین پشتیبان: امروز / دیروز / ۱۲ روز پیش» or «هنوز پشتیبان نگرفته‌اید».
String lastBackupLabel(DateTime? last, {DateTime? now}) {
  if (last == null) return 'هنوز پشتیبان نگرفته‌اید';
  final today = _day(now ?? DateTime.now());
  final days = today.difference(_day(last)).inDays;
  final when = switch (days) {
    <= 0 => 'امروز',
    1 => 'دیروز',
    _ => '${TextNormalizer.toPersianDigits('$days')} روز پیش',
  };
  return 'آخرین پشتیبان: $when';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
