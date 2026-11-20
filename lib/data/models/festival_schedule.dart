import 'event.dart';

/// One festival day and its events, in start-time order.
class ScheduleDay {
  const ScheduleDay({required this.date, required this.events});

  /// Festival calendar day (midnight, festival time).
  final DateTime date;
  final List<Event> events;
}

/// The festival schedule grouped by day.
class FestivalSchedule {
  const FestivalSchedule({required this.days, required this.omitted});

  static const empty = FestivalSchedule(days: [], omitted: []);

  final List<ScheduleDay> days;

  /// Events that fell outside the festival window and were left out.
  final List<Event> omitted;
}
