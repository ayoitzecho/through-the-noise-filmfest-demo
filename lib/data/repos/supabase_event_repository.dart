import 'package:flutter_it/flutter_it.dart';
import 'package:result_dart/result_dart.dart';

import '../models/event.dart';
import '../models/seat_map.dart';
import '../services/supabase_api_calls.dart';
import '../services/supabase_storage_calls.dart';
import 'event_repository.dart';

class SupabaseEventRepository implements EventRepository {
  SupabaseEventRepository({
    SupabaseApiCalls? api,
    SupabaseStorageCalls? storage,
  }) : _api = api ?? di<SupabaseApiCalls>(),
       _storage = storage ?? di<SupabaseStorageCalls>();

  final SupabaseApiCalls _api;
  final SupabaseStorageCalls _storage;

  @override
  AsyncResult<List<Event>> getEventList() async {
    try {
      final events = await _api.getAllEvents();
      return Success(events.map(_withImageUrl).toList());
    } on Exception catch (e) {
      return Failure(e);
    }
  }

  @override
  AsyncResult<Event> getEvent(String id) async {
    try {
      return Success(_withImageUrl(await _api.getEvent(id)));
    } on Exception catch (e) {
      return Failure(e);
    }
  }

  @override
  AsyncResult<SeatMap> getSeatMap(String eventId) async {
    try {
      final seats = await _api.getSeats(eventId);
      final reserved = await _api.getReservedSeatIds(eventId);
      return Success(SeatMap(seats: seats, reservedSeatIds: reserved));
    } on Exception catch (e) {
      return Failure(e);
    }
  }

  @override
  AsyncResult<String> createTicket(String eventId, Set<String> seatIds) async {
    try {
      final ticketId = await _api.createTicket(eventId, seatIds);
      if (ticketId == null) {
        return Failure(Exception('Supabase returned no ticket.'));
      }
      return Success(ticketId);
    } on Exception catch (e) {
      return Failure(e);
    } on StateError catch (e) {
      return Failure(Exception(e.message));
    }
  }

  /// Resolves the screening's stored bucket path into a loadable URL.
  Event _withImageUrl(Event event) {
    final screening = event.screening;
    final path = screening?.imagePath;
    if (screening == null || path == null || path.isEmpty) return event;
    return event.withScreening(
      screening.withImageUrl(_storage.publicUrl(path)),
    );
  }
}
