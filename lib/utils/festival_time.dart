/// Date/time helpers that use the festival's own time zone, so the schedule
/// reads the same no matter where the viewer's device is.
///
/// The festival runs in late March, when US Eastern time is EDT (UTC-4).
/// Update [festivalUtcOffset] if the festival moves to a different time zone
/// or season.
const festivalUtcOffset = Duration(hours: -4);
const festivalTimeZoneLabel = 'EDT';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Wall-clock time at the festival. The returned value is a UTC DateTime whose
/// fields (year, hour, ...) read as festival-local time.
DateTime toFestivalTime(DateTime instant) =>
    instant.toUtc().add(festivalUtcOffset);

/// The festival calendar day an instant falls on (time set to midnight).
DateTime festivalDay(DateTime instant) {
  final t = toFestivalTime(instant);
  return DateTime.utc(t.year, t.month, t.day);
}

/// e.g. "Friday 3/26"
String formatFestivalDay(DateTime day) =>
    '${_weekdays[day.weekday - 1]} ${day.month}/${day.day}';

/// e.g. "6:00 PM EDT"
String formatFestivalTime(DateTime instant) {
  final t = toFestivalTime(instant);
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final amPm = t.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $amPm $festivalTimeZoneLabel';
}

/// The festival's dates, as printed on passes.
const festivalDatesLabel = 'March 26–28, 2027';
