import 'package:result_dart/result_dart.dart';
import 'package:uuid/uuid.dart';

abstract class EventRepository {
  AsyncResult<void> getEvent(Uuid id);
  AsyncResult<void> getEventList();
}
