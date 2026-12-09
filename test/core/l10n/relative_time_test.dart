import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:notice_board/core/l10n/relative_time.dart';

void main() {
  final now = DateTime(2026, 12, 9, 12);

  RelativeTime ago(Duration elapsed) =>
      RelativeTime.between(now.subtract(elapsed), now);

  group('RelativeTime.between', () {
    test('under a minute is just now', () {
      expect(ago(const Duration(seconds: 30)), isA<JustNow>());
    });

    test('a time in the future (clock skew) is just now', () {
      expect(
        RelativeTime.between(now.add(const Duration(minutes: 3)), now),
        isA<JustNow>(),
      );
    });

    test('under an hour counts minutes', () {
      final result = ago(const Duration(minutes: 42));
      expect(result, isA<MinutesAgo>().having((r) => r.minutes, 'min', 42));
    });

    test('earlier today counts hours', () {
      final result = ago(const Duration(hours: 2, minutes: 10));
      expect(result, isA<HoursAgo>().having((r) => r.hours, 'hours', 2));
    });

    test('a late-night notice reads as hours, not yesterday', () {
      final earlyMorning = DateTime(2026, 12, 9, 2);
      final lateLastNight = DateTime(2026, 12, 8, 23);
      expect(
        RelativeTime.between(lateLastNight, earlyMorning),
        isA<HoursAgo>().having((r) => r.hours, 'hours', 3),
      );
    });

    test('the previous calendar day is yesterday', () {
      expect(
        RelativeTime.between(DateTime(2026, 12, 8, 10), now),
        isA<Yesterday>(),
      );
    });

    test('within a week shows the weekday', () {
      expect(
        RelativeTime.between(DateTime(2026, 12, 5, 9), now),
        isA<ThisWeek>(),
      );
    });

    test('older than a week shows the date', () {
      expect(RelativeTime.between(DateTime(2026, 11, 20), now), isA<Older>());
    });
  });

  test('Bangla number formatting uses Bangla digits', () {
    expect(NumberFormat.decimalPattern('bn').format(25), '২৫');
  });
}
