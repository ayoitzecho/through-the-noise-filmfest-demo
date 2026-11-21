import 'package:flutter_it/flutter_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart.dart';
import '../models/event.dart';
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

  /// IDs of the seats already on a ticket for [eventId].
  Future<Set<String>> getReservedSeatIds(String eventId) async {
    final rows = await _db
        .from('ticket_seat')
        .select('seat_id, ticket!inner(event_id)')
        .eq('ticket.event_id', eventId);
    return rows.map((r) => r['seat_id'] as String).toSet();
  }

  /// Creates one ticket for [eventId] holding all of [seatIds] and returns
  /// its ID, or null if Supabase returned no row. Throws [StateError] if no
  /// user is signed in.
  Future<String?> createTicket(String eventId, Set<String> seatIds) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in to reserve seats.');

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
    } catch (_) {
      // Don't leave a ticket with no seats behind.
      await _db.from('ticket').delete().eq('id', ticketId);
      rethrow;
    }
    return ticketId;
  }

  /// Returns null if the signed-in user has no cart yet.
  Future<Cart?> getCart() async {
    final userId = _auth.currentUser!.id;

    final row = await _db
        .from('cart')
        .select('''
      id,
      cart_item(
        id,
        product_id,
        product(id, name, price_cents)
      )
    ''')
        .eq('user_id', userId)
        .maybeSingle();
    return row == null ? null : Cart.fromJson(row);
  }

  Future<void> postCartItem(String cartId, String productId) async {
    await _db.from('cart_item').insert({
      'cart_id': cartId,
      'product_id': productId,
    });
  }

  /*
  WARNING: Testers should not send real payment info to Stripe.
  It is bad practice and will automatically decline.
   */
  Future<void> collectPayment() async {
    return;
  }
}
