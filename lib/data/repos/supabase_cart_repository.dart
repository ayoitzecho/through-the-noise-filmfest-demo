import 'package:flutter_it/flutter_it.dart';
import 'package:result_dart/result_dart.dart';

import '../models/cart.dart';
import '../models/reserved_ticket.dart';
import '../services/supabase_api_calls.dart';
import '../services/supabase_storage_calls.dart';
import 'cart_repository.dart';

class SupabaseCartRepository implements CartRepository {
  SupabaseCartRepository({SupabaseApiCalls? api, SupabaseStorageCalls? storage})
    : _api = api ?? di<SupabaseApiCalls>(),
      _storage = storage ?? di<SupabaseStorageCalls>();

  final SupabaseApiCalls _api;
  final SupabaseStorageCalls _storage;

  @override
  AsyncResult<Cart> getCart() =>
      _guard(() async => await _api.getCart() ?? Cart.none);

  @override
  AsyncResult<List<ReservedTicket>> getReservedTickets() => _guard(() async {
    final tickets = await _api.getReservedTickets();
    return [
      for (final t in tickets) t.withEvent(_storage.withPosterUrl(t.event)),
    ];
  });

  @override
  AsyncResult<Unit> addCartItems(String cartId, List<String> productIds) =>
      _guard(() async {
        await _api.addCartItems(cartId, productIds);
        return unit;
      });

  @override
  AsyncResult<Unit> addPass(String passName) => _guard(() async {
    await _api.addPassToCart(passName);
    return unit;
  });

  @override
  AsyncResult<Unit> deleteCartItems(List<String> cartItemIds) =>
      _guard(() async {
        await _api.deleteCartItems(cartItemIds);
        return unit;
      });

  @override
  AsyncResult<Unit> removeTicket(String ticketId, List<String> cartItemIds) =>
      _guard(() async {
        // Cart items first: if releasing the seats fails, the user can
        // still see and retry the line.
        await _api.deleteCartItems(cartItemIds);
        await _api.deleteTicket(ticketId);
        return unit;
      });

  AsyncResult<T> _guard<T extends Object>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Exception catch (e) {
      return Failure(e);
    }
  }
}
