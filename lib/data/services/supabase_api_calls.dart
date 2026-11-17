import 'package:supabase_codegen_flutter/supabase_codegen_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../main.dart';

final class SupabaseApiCalls {
  void getAllEvents() async {
    final events = await getIt<PostgrestClient>()
        .from('event')
        .select('''
      id,
      name,
      description,
      starts_at,
      location_id,
      event_type_id,
      location(id, name),
      event_type(id, name),
      screening(id, director, genre, runtime_min, image_url)
    ''')
        .order('starts_at');
  }

  void getEvent(Uuid eventId) async {
    final event = await getIt<PostgrestClient>()
        .from('event')
        .select('''
      id,
      name,
      description,
      starts_at,
      location_id,
      event_type_id,
      location(id, name),
      event_type(id, name),
      screening(id, director, genre, runtime_min, image_url)
    ''')
        .eq('id', eventId)
        .single();
  }

  void getSeats(Uuid eventId) async {
    final eventRow = await getIt<PostgrestClient>()
        .from('event')
        .select('location_id')
        .eq('id', eventId)
        .single();

    final seats = await getIt<PostgrestClient>()
        .from('seat')
        .select(
          'id, row, position, is_handicap, seat_type(id, name, product_id)',
        )
        .eq('location_id', eventRow['location_id'])
        .order('row')
        .order('position');
  }

  void getCart() async {
    final userId = getIt<GoTrueClient>().currentUser!.id;

    final cart = await getIt<PostgrestClient>()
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
  }

  void postCartItem(Uuid cartId, Uuid productId) async {
    await getIt<PostgrestClient>().from('cart_item').insert({
      'cart_id': cartId,
      'product_id': productId,
    });
  }

  /*
  WARNING: Testers should not send real payment info to Stripe.
  It is bad practice and will automatically decline.
   */
  void collectPayment() async {
    return;
  }
}
