/// Calendar-day helpers. Server-side days are Europe/Zurich; the app uses the
/// device's local day, which is the same for players living in Switzerland.
DateTime dayOf(DateTime moment) {
  final local = moment.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// `yyyy-mm-dd`, the format of a Postgres `date`.
String dayKey(DateTime day) {
  final d = dayOf(day);
  final month = d.month.toString().padLeft(2, '0');
  final dayOfMonth = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$dayOfMonth';
}

/// Parses a Postgres `date` (`yyyy-mm-dd`) as a local calendar day.
DateTime parseDay(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// [day] moved by [days], safe across clock changes.
DateTime addDays(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

/// Number of calendar days from [from] to [to].
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
