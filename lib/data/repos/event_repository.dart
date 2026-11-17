import 'package:result_dart/result_dart.dart';

import '../models/event.dart';

abstract class EventRepository {
  AsyncResult<Event> getEvent(String id);
  AsyncResult<List<Event>> getEventList();
}
