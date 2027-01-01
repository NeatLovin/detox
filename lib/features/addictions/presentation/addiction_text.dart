import '../../../core/l10n/l10n.dart';
import '../domain/addiction.dart';

/// The label inside a sentence: "Snus" becomes "snus". A custom one can be a
/// name ("TikTok"), so it stays as typed.
String labelInSentence(Addiction addiction) {
  final label = addiction.label;
  final isPlainWord =
      addiction.type != AddictionType.custom &&
      label.isNotEmpty &&
      label.substring(1) == label.substring(1).toLowerCase();
  return isPlainWord ? label.toLowerCase() : label;
}

/// "4 jours 19 h", "19 h 12 min", "12 min".
String streakText(AppLocalizations l10n, Duration clean) {
  if (clean.inDays >= 1) return l10n.streakDays(clean.inDays, clean.inHours % 24);
  if (clean.inHours >= 1) return l10n.streakHours(clean.inHours, clean.inMinutes % 60);
  return l10n.streakMinutes(clean.inMinutes);
}

/// "11 jours", or the hours under one day.
String recordText(AppLocalizations l10n, Duration record) => record.inDays >= 1
    ? l10n.durationDays(record.inDays)
    : l10n.durationHours(record.inHours);

/// How the current streak compares with the best one.
String recordSentence(AppLocalizations l10n, Addiction addiction, Duration clean) {
  if (addiction.bestStreakSeconds == 0) return l10n.homeFirstStreak;
  final best = Duration(seconds: addiction.bestStreakSeconds);
  return clean >= best ? l10n.homeNewRecord : l10n.homeRecord(recordText(l10n, best));
}
