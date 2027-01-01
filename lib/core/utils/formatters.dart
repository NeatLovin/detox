import 'package:intl/intl.dart';

const _locale = 'fr_CH';

String capitalize(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

/// "21 h 15"
String formatTime(DateTime value) => DateFormat("H 'h' mm", _locale).format(value.toLocal());

/// "16 déc. 2026"
String formatDate(DateTime value) => DateFormat('d MMM yyyy', _locale).format(value.toLocal());

/// "16 décembre à 21 h 15"
String formatDateTime(DateTime value) =>
    '${DateFormat('d MMMM', _locale).format(value.toLocal())} à ${formatTime(value)}';

/// "Mercredi 16 décembre"
String formatDayLong(DateTime value) =>
    capitalize(DateFormat('EEEE d MMMM', _locale).format(value.toLocal()));

/// "Décembre", with the year when it is not [today]'s.
String formatMonth(DateTime month, DateTime today) => capitalize(
  DateFormat(month.year == today.year ? 'MMMM' : 'MMMM yyyy', _locale).format(month),
);

/// "Déc."
String formatMonthShort(DateTime month) => capitalize(DateFormat('MMM', _locale).format(month));

String formatChf(double amount) => '${NumberFormat('#,##0.00', _locale).format(amount)} CHF';

/// "8 000", "7,5"
String formatNumber(num value) => NumberFormat('#,##0.##', _locale).format(value);

String formatCount(num value) => NumberFormat('#,##0', _locale).format(value.floor());
