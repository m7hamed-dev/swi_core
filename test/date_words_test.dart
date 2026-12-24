import 'package:flutter_test/flutter_test.dart';
import 'package:swi_core/swi_core.dart';

void main() {
  final now = DateTime(2026, 12, 24, 12);
  const ar = DateWords(arabic: true);
  const en = DateWords(arabic: false);

  test('today and yesterday are named', () {
    expect(ar.day('2026-12-24 09:00:00', now: now), 'اليوم');
    expect(ar.day('2026-12-23', now: now), 'أمس');
    expect(en.day('2026-12-23', now: now), 'Yesterday');
  });

  test('another day is written out, with its year when it is not this one', () {
    expect(ar.day('2026-12-20 11:26:00', now: now), '20 ديسمبر');
    expect(ar.day('2025-03-01', now: now), '1 مارس 2025');
    expect(ar.heading('2026-12-20', now: now), 'الأحد 20 ديسمبر');
    expect(en.heading('2026-12-20', now: now), 'Sun 20 Dec');
  });

  test('the time is shown only when the server sent one', () {
    expect(en.dayAndTime('2026-12-24 09:05:00', now: now), '\u2068Today\u2069 · \u206809:05\u2069');
    expect(en.dayAndTime('2026-12-24', now: now), 'Today');
    expect(DateWords.columns('2026-12-24 09:05:33'), ('2026-12-24', '09:05'));
    expect(DateWords.columns('2026-12-24'), ('2026-12-24', ''));
  });

  test('a line leaves out what is missing', () {
    expect(joinLine(['a', '', null, 'b']), '\u2068a\u2069 · \u2068b\u2069');
    expect(joinLine(const []), '');
  });

  test('what is not a date comes back as it came', () {
    expect(ar.day('قبل يومين', now: now), 'قبل يومين');
    expect(ar.dayAndTime('', now: now), '');
    expect(ar.heading('empty', now: now), isNull);
    expect(DateWords.columns('empty'), ('empty', ''));
  });
}
