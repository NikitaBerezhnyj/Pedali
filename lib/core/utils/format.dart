import 'package:intl/intl.dart';
import 'package:pedali/l10n/app_localizations.dart';

String formatDuration(Duration duration, AppLocalizations t) {
  final h = duration.inHours;
  final m = duration.inMinutes.remainder(60);
  final s = duration.inSeconds.remainder(60);

  if (h > 0) {
    return '$h${t.hourShort} $m${t.minuteShort}';
  }

  return '$m${t.minuteShort} $s${t.secondShort}';
}

String formatStartedAt(int startedAtMs, {required String locale}) {
  final dt = DateTime.fromMillisecondsSinceEpoch(
    startedAtMs,
    isUtc: true,
  ).toLocal();

  return DateFormat.yMd(locale).format(dt);
}

String formatRideDay(int startedAtMs, {required String locale}) =>
    toBeginningOfSentenceCase(
      DateFormat.MMMMEEEEd(
        locale,
      ).format(DateTime.fromMillisecondsSinceEpoch(startedAtMs)),
    );

String formatMonth(DateTime month, {required String locale}) =>
    toBeginningOfSentenceCase(DateFormat.yMMMM(locale).format(month));

String formatTime(int startedAtMs, {required String locale}) => DateFormat.Hm(
  locale,
).format(DateTime.fromMillisecondsSinceEpoch(startedAtMs));
