import 'package:result_dart/result_dart.dart';
import 'package:uuid/uuid.dart';

abstract class ScreeningRepository {
  AsyncResult<void> getScreening(Uuid id);
}
