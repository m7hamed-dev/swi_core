import 'package:swi_core/src/helpers/join_line.dart';

/// A server's date ("2026-09-24 09:34") as a person says it. Whatever is not a
/// date comes back as it came, so nothing the server sends is ever hidden.
///
/// The names are written out rather than taken from intl: both apps write
/// their numbers in Latin digits, and intl's Arabic may not.
class DateWords {
  const DateWords({required this.arabic});

  final bool arabic;

  /// What "today" is counted from. Fixed in tests, whose pictures would
  /// otherwise change with the day they are run on.
  static DateTime Function() clock = DateTime.now;

  static DateTime? _parse(String value) => DateTime.tryParse(value.trim())?.toLocal();

  static bool _hasTime(String value) => value.contains(':');

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Today, yesterday, or the day with its weekday: "الخميس 24 سبتمبر". Null
  /// when [value] is not a date.
  String? heading(String value, {DateTime? now}) => _day(value, now: now, weekday: true);

  /// [heading] without the weekday: "24 سبتمبر". For a line with little room.
  String day(String value, {DateTime? now}) => _day(value, now: now, weekday: false) ?? value;

  /// The time alone: "09:34".
  String time(String value) {
    final date = _parse(value);
    return date == null ? value : '${_two(date.hour)}:${_two(date.minute)}';
  }

  /// The day and its time: "أمس · 09:34", or the day alone when it came
  /// without one. Without its [weekday] where there is little room.
  String dayAndTime(String value, {DateTime? now, bool weekday = true}) {
    final day = _day(value, now: now, weekday: weekday);
    if (day == null) return value;
    return _hasTime(value) ? joinLine([day, time(value)]) : day;
  }

  /// The month of [date]: "سبتمبر", with its year when it is not this one.
  String month(DateTime date, {DateTime? now}) => [
    (arabic ? _monthsAr : _monthsEn)[date.month - 1],
    if (date.year != (now ?? clock()).year) '${date.year}',
  ].join(' ');

  /// For a column of dates, which is read down and compared: "2026-09-24" and
  /// "09:34". The second is empty when there is no time.
  static (String, String) columns(String value) {
    final date = _parse(value);
    if (date == null) return (value.trim(), '');
    return (
      '${date.year}-${_two(date.month)}-${_two(date.day)}',
      _hasTime(value) ? '${_two(date.hour)}:${_two(date.minute)}' : '',
    );
  }

  String? _day(String value, {required bool weekday, DateTime? now}) {
    final date = _parse(value);
    if (date == null) return null;
    final today = now ?? clock();
    // By calendar day, in UTC so that a clock change does not lose an hour.
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (days == 0) return arabic ? 'اليوم' : 'Today';
    if (days == 1) return arabic ? 'أمس' : 'Yesterday';
    return [
      if (weekday) (arabic ? _weekdaysAr : _weekdaysEn)[date.weekday - 1],
      '${date.day}',
      (arabic ? _monthsAr : _monthsEn)[date.month - 1],
      if (date.year != today.year) '${date.year}',
    ].join(' ');
  }

  static const _weekdaysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  static const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
}
