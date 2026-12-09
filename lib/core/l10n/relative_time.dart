/// How long ago something happened, as a category the UI can phrase in any
/// language. Kept free of Flutter and localization so the rules are easy to
/// unit test.
sealed class RelativeTime {
  const RelativeTime();

  /// Classifies [time] relative to [now] (normally the server's clock).
  factory RelativeTime.between(DateTime time, DateTime now) {
    final elapsed = now.difference(time);
    if (elapsed < const Duration(minutes: 1)) return const JustNow();
    if (elapsed < const Duration(hours: 1)) {
      return MinutesAgo(elapsed.inMinutes);
    }

    final days = _calendarDaysBetween(time, now);
    // A late-night notice reads better as "3 h ago" than "Yesterday".
    if (days == 0 || elapsed < const Duration(hours: 6)) {
      return HoursAgo(elapsed.inHours);
    }
    if (days == 1) return const Yesterday();
    if (days < 7) return ThisWeek(time);
    return Older(time);
  }

  /// Whole calendar days between two moments in local time. Built on UTC
  /// dates so daylight-saving shifts can't produce off-by-one results.
  static int _calendarDaysBetween(DateTime from, DateTime to) {
    final a = from.toLocal();
    final b = to.toLocal();
    return DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
  }
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

/// Within the last week: shown as a weekday ("Mon").
final class ThisWeek extends RelativeTime {
  const ThisWeek(this.time);
  final DateTime time;
}

/// Older than a week: shown as a short date ("3 Dec").
final class Older extends RelativeTime {
  const Older(this.time);
  final DateTime time;
}
