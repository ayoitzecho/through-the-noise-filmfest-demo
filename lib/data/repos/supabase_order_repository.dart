import 'package:flutter_it/flutter_it.dart';
import 'package:result_dart/result_dart.dart';

import '../models/placed_order.dart';
import '../services/supabase_api_calls.dart';
import 'order_repository.dart';

class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository({SupabaseApiCalls? api})
    : _api = api ?? di<SupabaseApiCalls>();

  final SupabaseApiCalls _api;

  @override
  AsyncResult<List<PlacedOrder>> getMyOrders() => _guard(_api.getMyOrders);

  @override
  AsyncResult<Map<String, String>> getPassNamesByProduct() =>
      _guard(_api.getPassNamesByProduct);

  AsyncResult<T> _guard<T extends Object>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Exception catch (e) {
      return Failure(e);
    }
  }
}
