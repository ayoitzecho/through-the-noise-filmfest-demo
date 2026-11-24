import 'package:flutter/foundation.dart';
import 'package:flutter_it/flutter_it.dart';

import '../data/models/event.dart';
import '../data/models/festival_schedule.dart';
import '../data/models/seat_map.dart';
import '../data/repos/event_repository.dart';
import '../utils/festival_time.dart';
import 'auth_manager.dart';

/// Event-related logic the UI can watch and trigger.
class EventManager {
  EventManager({EventRepository? repo, AuthManager? auth})
    : _repo = repo ?? di<EventRepository>(),
      _auth = auth ?? di<AuthManager>();

  final EventRepository _repo;
  final AuthManager _auth;

  /// Loads one event by ID, e.g. when a movie page is opened from its URL.
  Future<Event> fetchEvent(String id) async =>
      (await _repo.getEvent(id)).getOrThrow();

  /// Length of the festival in days. Events outside this window are omitted.
  static const festivalLengthDays = 3;

  /// Loads all events that are movie screenings.
  late final loadMoviesCommand = Command.createAsyncNoParam<List<Event>>(
    () async {
      final events = (await _repo.getEventList()).getOrThrow();
      return events.where((e) => e.isMovie).toList();
    },
    initialValue: const [],
  );

  /// Loads every event and groups it by festival day.
  late final loadScheduleCommand = Command.createAsyncNoParam<FestivalSchedule>(
    () async {
      final events = (await _repo.getEventList()).getOrThrow();
      final schedule = buildSchedule(events);
      if (schedule.omitted.isNotEmpty) {
        final names = schedule.omitted.map((e) => e.name).join(', ');
        debugPrint('Schedule: omitted events outside the festival: $names');
      }
      return schedule;
    },
    initialValue: FestivalSchedule.empty,
  );

  /// Groups [events] by festival day. The festival window is the
  /// [festivalLengthDays]-day span that contains the most events; anything
  /// outside it is treated as an outlier and returned in `omitted`.
  @visibleForTesting
  static FestivalSchedule buildSchedule(List<Event> events) {
    if (events.isEmpty) return FestivalSchedule.empty;

    final sorted = [...events]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

    bool inWindow(DateTime day, DateTime start) =>
        !day.isBefore(start) &&
        day.isBefore(start.add(const Duration(days: festivalLengthDays)));

    // Pick the window start that captures the most events (earliest on ties).
    final candidateStarts = sorted.map((e) => festivalDay(e.startsAt)).toSet();
    var windowStart = candidateStarts.first;
    var bestCount = -1;
    for (final start in candidateStarts) {
      final count = sorted
          .where((e) => inWindow(festivalDay(e.startsAt), start))
          .length;
      if (count > bestCount) {
        bestCount = count;
        windowStart = start;
      }
    }

    final byDay = <DateTime, List<Event>>{};
    final omitted = <Event>[];
    for (final event in sorted) {
      final day = festivalDay(event.startsAt);
      if (inWindow(day, windowStart)) {
        byDay.putIfAbsent(day, () => []).add(event);
      } else {
        omitted.add(event);
      }
    }

    final days =
        byDay.entries
            .map((e) => ScheduleDay(date: e.key, events: e.value))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return FestivalSchedule(days: days, omitted: omitted);
  }

  /// Loads the seat map for one event. The parameter is the event ID.
  late final loadSeatMapCommand = Command.createAsync<String, SeatMap>(
    (eventId) async => (await _repo.getSeatMap(eventId)).getOrThrow(),
    initialValue: SeatMap.empty,
  );

  /// Posts the selected seats for an event as one ticket. Fails if nothing
  /// is selected, sign-in fails, or Supabase returns no ticket.
  late final createTicketCommand =
      Command.createAsyncNoResult<({String eventId, Set<String> seatIds})>((
        p,
      ) async {
        if (p.seatIds.isEmpty) {
          throw Exception('Please select at least one seat.');
        }
        // The background sign-in may have failed or still be running;
        // this waits for it or retries, and throws a readable error.
        await _auth.ensureSignedIn();
        (await _repo.createTicket(p.eventId, p.seatIds)).getOrThrow();
      });

  void dispose() {
    createTicketCommand.dispose();
    loadMoviesCommand.dispose();
    loadScheduleCommand.dispose();
    loadSeatMapCommand.dispose();
  }
}
