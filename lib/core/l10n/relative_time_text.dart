import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'locale_keys.g.dart';
import 'relative_time.dart';

extension RelativeTimeText on BuildContext {
  /// Phrases [time] relative to [now] in the current language, e.g.
  /// "2 h ago" / "২ ঘণ্টা আগে", "Yesterday" / "গতকাল", "Mon" / "সোম".
  String relativeTime(DateTime time, {required DateTime now}) {
    final languageTag = locale.toLanguageTag();
    // Uses the locale's own digits: 2 in English, ২ in Bangla.
    final numbers = NumberFormat.decimalPattern(languageTag);

    return switch (RelativeTime.between(time, now)) {
      JustNow() => tr(LocaleKeys.time_just_now),
      MinutesAgo(:final minutes) => plural(
        LocaleKeys.time_minutes_ago,
        minutes,
        format: numbers,
      ),
      HoursAgo(:final hours) => plural(
        LocaleKeys.time_hours_ago,
        hours,
        format: numbers,
      ),
      Yesterday() => tr(LocaleKeys.time_yesterday),
      ThisWeek(:final time) => DateFormat.E(languageTag).format(time.toLocal()),
      Older(:final time) => DateFormat.MMMd(languageTag).format(time.toLocal()),
    };
  }
}
