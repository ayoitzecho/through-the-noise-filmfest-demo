import 'package:result_dart/result_dart.dart';
import 'package:uuid/uuid.dart';

abstract class LocationRepository {
  AsyncResult<void> getLocation(Uuid id);
}
