import 'package:result_dart/result_dart.dart';

import '../models/cart.dart';
import '../models/reserved_ticket.dart';

abstract class CartRepository {
  /// The user's cart, or [Cart.none] if they don't have one yet.
  AsyncResult<Cart> getCart();

  /// The user's tickets with event and seats, newest first.
  AsyncResult<List<ReservedTicket>> getReservedTickets();

  /// Adds one cart item per entry in [productIds].
  AsyncResult<Unit> addCartItems(String cartId, List<String> productIds);

  /// Adds one of the pass named [passName] (e.g. "Signal"), creating the
  /// cart if the user has none yet.
  AsyncResult<Unit> addPass(String passName);

  AsyncResult<Unit> deleteCartItems(List<String> cartItemIds);

  /// Deletes [cartItemIds] and releases the reservation [ticketId].
  AsyncResult<Unit> removeTicket(String ticketId, List<String> cartItemIds);
}
