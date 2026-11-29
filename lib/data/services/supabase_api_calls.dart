import 'package:flutter_it/flutter_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart.dart';
import '../models/event.dart';
import '../models/placed_order.dart';
import '../models/reserved_ticket.dart';
import '../models/seat.dart';

/// Talks to Supabase and converts rows into data models.
/// Holds no app state; managers decide what to do with the results.
final class SupabaseApiCalls {
  SupabaseApiCalls({PostgrestClient? db, GoTrueClient? auth})
    : _db = db ?? di<PostgrestClient>(),
      _auth = auth ?? di<GoTrueClient>();

  final PostgrestClient _db;
  final GoTrueClient _auth;

  static const _eventColumns = '''
    id,
    name,
    description,
    starts_at,
    location_id,
    event_type_id,
    location(id, name),
    event_type(id, name),
    screening(id, director, genre, runtime_min, image_url)
  ''';

  Future<List<Event>> getAllEvents() async {
    final rows = await _db
        .from('event')
        .select(_eventColumns)
        .order('starts_at');
    return rows.map(Event.fromJson).toList();
  }

  Future<Event> getEvent(String eventId) async {
    final row = await _db
        .from('event')
        .select(_eventColumns)
        .eq('id', eventId)
        .single();
    return Event.fromJson(row);
  }

  Future<List<Seat>> getSeats(String eventId) async {
    final eventRow = await _db
        .from('event')
        .select('location_id')
        .eq('id', eventId)
        .single();

    final rows = await _db
        .from('seat')
        .select(
          'id, row, position, is_handicap, seat_type(id, name, product_id)',
        )
        .eq('location_id', eventRow['location_id'])
        .order('row')
        .order('position');
    return rows.map(Seat.fromJson).toList();
  }

  /// The cheapest seat price at each location, in cents, keyed by location
  /// ID. Locations with no priced seats are left out.
  Future<Map<String, int>> getMinSeatPriceCentsByLocation() async {
    final rows = await _db
        .from('seat')
        .select('location_id, seat_type(product(price_cents))');
    final mins = <String, int>{};
    for (final row in rows) {
      // seat_type and product are null when a seat has no price yet.
      final seatType = row['seat_type'] as Map<String, dynamic>?;
      final product = seatType?['product'] as Map<String, dynamic>?;
      final price = (product?['price_cents'] as num?)?.toInt();
      if (price == null) continue;
      final locationId = row['location_id'] as String;
      final current = mins[locationId];
      if (current == null || price < current) mins[locationId] = price;
    }
    return mins;
  }

  /// IDs of the seats already on a ticket for [eventId].
  Future<Set<String>> getReservedSeatIds(String eventId) async {
    final rows = await _db
        .from('ticket_seat')
        .select('seat_id, ticket!inner(event_id)')
        .eq('ticket.event_id', eventId);
    return rows.map((r) => r['seat_id'] as String).toSet();
  }

  /// Reserves [seatIds] for [eventId] as one ticket and adds each seat to the
  /// user's cart as its seat type's product. Returns the ticket ID, or null
  /// if Supabase returned no ticket row. Throws [StateError] if no user is
  /// signed in.
  Future<String?> createTicket(String eventId, Set<String> seatIds) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in to reserve seats.');

    // Price every seat before reserving anything.
    final seatProducts = await _seatProductIds(seatIds);
    final cartId = await _getOrCreateCartId(user.id);

    final ticket = await _db
        .from('ticket')
        .insert({
          'event_id': eventId,
          'user_id': user.id,
          'reserved_at': DateTime.now().toUtc().toIso8601String(),
        })
        .select('id')
        .maybeSingle();
    final ticketId = ticket?['id'] as String?;
    if (ticketId == null) return null;

    try {
      await _db.from('ticket_seat').insert([
        for (final seatId in seatIds)
          {'ticket_id': ticketId, 'seat_id': seatId},
      ]);
      await addCartItems(cartId, [
        for (final seatId in seatIds) seatProducts[seatId]!,
      ]);
    } catch (_) {
      // Don't leave a half-made reservation behind.
      await deleteTicket(ticketId);
      rethrow;
    }
    return ticketId;
  }

  /// The `seat_type` product (the price) of each seat in [seatIds].
  Future<Map<String, String>> _seatProductIds(Set<String> seatIds) async {
    final seats = await _db
        .from('seat')
        .select('id, seat_type(product_id)')
        .inFilter('id', seatIds.toList());
    // Decoded JSON objects are Map<String, dynamic>, never Map<String,
    // String>. `seat_type` is null when that table isn't readable (RLS), and
    // `product_id` is a nullable column, so skip seats without a price.
    final products = <String, String>{
      for (final seat in seats)
        if ((seat['seat_type'] as Map<String, dynamic>?)?['product_id']
            case final String productId)
          seat['id'] as String: productId,
    };
    // Check here, before anything is reserved, rather than failing on a
    // missing entry halfway through createTicket.
    if (products.length != seatIds.length) {
      throw Exception("Some of these seats don't have a price yet.");
    }
    return products;
  }

  Future<String> _getOrCreateCartId(String userId) async {
    Future<String?> existingId() async {
      final row = await _db
          .from('cart')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();
      return row?['id'] as String?;
    }

    final existing = await existingId();
    if (existing != null) return existing;
    try {
      // user_id defaults to auth.uid().
      final created = await _db.from('cart').insert({}).select('id').single();
      return created['id'] as String;
    } on PostgrestException catch (e) {
      // cart.user_id is unique. If another request (e.g. a second Add to
      // Cart tapped at the same time) created the cart first, use that one.
      if (e.code != '23505') rethrow;
      final id = await existingId();
      if (id == null) rethrow;
      return id;
    }
  }

  /// The signed-in user's cart, or null if they have none yet (or aren't
  /// signed in). Each product says whether it's a pass or a seat type.
  Future<Cart?> getCart() async {
    final userId = _auth.currentUser?.id;
    if (userId == null) return null;

    final row = await _db
        .from('cart')
        .select('''
      id,
      cart_item(
        id,
        product_id,
        product(id, name, price_cents, pass(id), seat_type(id))
      )
    ''')
        .eq('user_id', userId)
        .maybeSingle();
    return row == null ? null : Cart.fromJson(row);
  }

  /// The signed-in user's tickets with their event and seats, newest first.
  Future<List<ReservedTicket>> getReservedTickets() async {
    final userId = _auth.currentUser?.id;
    if (userId == null) return const [];

    final rows = await _db
        .from('ticket')
        .select('''
      id,
      reserved_at,
      event($_eventColumns),
      ticket_seat(
        seat(id, row, position, is_handicap, seat_type(id, name, product_id))
      )
    ''')
        .eq('user_id', userId)
        .order('reserved_at', ascending: false);
    return rows.map(ReservedTicket.fromJson).toList();
  }

  /// Adds one of the pass named [passName] (e.g. "Signal") to the user's
  /// cart, creating the cart if needed. Throws [StateError] if no user is
  /// signed in.
  Future<void> addPassToCart(String passName) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in to add passes.');

    final pass = await _db
        .from('pass')
        .select('product_id')
        .eq('name', passName)
        .maybeSingle();
    final productId = pass?['product_id'] as String?;
    if (productId == null) {
      throw Exception("The $passName pass isn't on sale yet.");
    }

    final cartId = await _getOrCreateCartId(user.id);
    await addCartItems(cartId, [productId]);
  }

  /// The signed-in user's completed orders, oldest first.
  Future<List<PlacedOrder>> getMyOrders() async {
    final userId = _auth.currentUser?.id;
    if (userId == null) return const [];

    final rows = await _db
        .from('order')
        .select('order_number, email, magic_link_email, items')
        .eq('user_id', userId)
        .order('order_number');
    return rows.map(PlacedOrder.fromJson).toList();
  }

  /// Each pass's name keyed by its product ID.
  Future<Map<String, String>> getPassNamesByProduct() async {
    final rows = await _db.from('pass').select('name, product_id');
    return {
      for (final row in rows)
        if (row['product_id'] case final String productId)
          productId: row['name'] as String,
    };
  }

  /// Adds one `cart_item` per entry of [productIds] (repeats allowed).
  Future<void> addCartItems(String cartId, List<String> productIds) async {
    if (productIds.isEmpty) return;
    await _db.from('cart_item').insert([
      for (final productId in productIds)
        {'cart_id': cartId, 'product_id': productId},
    ]);
  }

  Future<void> deleteCartItems(List<String> cartItemIds) async {
    if (cartItemIds.isEmpty) return;
    await _db.from('cart_item').delete().inFilter('id', cartItemIds);
  }

  /// Releases a reservation: its seats, then the ticket itself.
  Future<void> deleteTicket(String ticketId) async {
    await _db.from('ticket_seat').delete().eq('ticket_id', ticketId);
    await _db.from('ticket').delete().eq('id', ticketId);
  }

  /*
  WARNING: Testers should not send real payment info to Stripe.
  It is bad practice and will automatically decline.
   */
  Future<void> collectPayment() async {
    return;
  }
}
