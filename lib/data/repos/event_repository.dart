import 'package:result_dart/result_dart.dart';

import '../models/event.dart';
import '../models/seat_map.dart';

abstract class EventRepository {
  AsyncResult<Event> getEvent(String id);
  AsyncResult<List<Event>> getEventList();

  /// Seats at the event's location and which are reserved for this event.
  AsyncResult<SeatMap> getSeatMap(String eventId);
}
