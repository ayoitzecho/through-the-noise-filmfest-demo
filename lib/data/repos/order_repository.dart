import 'package:result_dart/result_dart.dart';

import '../models/placed_order.dart';

abstract class OrderRepository {
  /// The signed-in user's completed orders, oldest first. Empty if they have
  /// none or aren't signed in.
  AsyncResult<List<PlacedOrder>> getMyOrders();

  /// Each pass's name (e.g. "Signal") keyed by its product ID, to tell which
  /// order items are passes.
  AsyncResult<Map<String, String>> getPassNamesByProduct();
}
