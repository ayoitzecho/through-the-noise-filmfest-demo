import 'package:flutter/foundation.dart';
import 'package:flutter_it/flutter_it.dart';

import '../data/models/cart.dart';
import '../data/models/cart_line.dart';
import '../data/models/placed_order.dart';
import '../data/models/reserved_ticket.dart';
import '../data/repos/cart_repository.dart';
import '../data/repos/order_repository.dart';
import 'cart_manager.dart';

/// One pass the user bought.
class OwnedPass {
  const OwnedPass({
    required this.passName,
    required this.orderNumber,
    required this.holderEmail,
    required this.code,
  });

  /// e.g. "Signal"
  final String passName;
  final int orderNumber;
  final String holderEmail;

  /// What the pass's barcode encodes, unique per pass.
  final String code;
}

/// Everything the user has paid for.
class MyTickets {
  const MyTickets({
    required this.passes,
    required this.screenings,
    required this.orderCount,
  });

  static const empty = MyTickets(passes: [], screenings: [], orderCount: 0);

  final List<OwnedPass> passes;

  /// Paid screening tickets, soonest first.
  final List<ReservedTicket> screenings;

  /// How many completed orders the account has.
  final int orderCount;

  bool get isEmpty => passes.isEmpty && screenings.isEmpty;
}

/// The signed-in user's purchased passes and screening tickets.
class MyTicketsManager {
  MyTicketsManager({OrderRepository? orders, CartRepository? cart})
    : _orders = orders ?? di<OrderRepository>(),
      _cart = cart ?? di<CartRepository>();

  final OrderRepository _orders;
  final CartRepository _cart;

  late final loadCommand = Command.createAsyncNoParam<MyTickets>(() async {
    // The four reads don't depend on each other, so run them together.
    // Each repository call reports failure as a Result, not a throw.
    final (orders, passNames, cart, tickets) = await (
      _orders.getMyOrders(),
      _orders.getPassNamesByProduct(),
      _cart.getCart(),
      _cart.getReservedTickets(),
    ).wait;
    return build(
      orders.getOrThrow(),
      passNames.getOrThrow(),
      cart.getOrThrow(),
      tickets.getOrThrow(),
    );
  }, initialValue: MyTickets.empty);

  /// Passes come from the orders' items. Screening tickets are the user's
  /// tickets minus the ones still in their cart: a ticket is created when
  /// seats are reserved, before payment, and paying empties the cart.
  @visibleForTesting
  static MyTickets build(
    List<PlacedOrder> orders,
    Map<String, String> passNamesByProduct,
    Cart cart,
    List<ReservedTicket> tickets,
  ) {
    final passes = [
      for (final order in orders)
        for (final (i, item) in order.items.indexed)
          if (passNamesByProduct[item.productId] case final name?)
            OwnedPass(
              passName: name,
              orderNumber: order.orderNumber,
              holderEmail: order.email,
              code: 'TTN-${order.orderNumber}-P${i + 1}',
            ),
    ];

    final unpaid = {
      for (final line in CartManager.buildContents(cart, tickets).lines)
        if (line is MovieLine) line.ticketId,
    };
    final screenings = [
      for (final t in tickets)
        if (!unpaid.contains(t.id) && t.seats.isNotEmpty) t,
    ]..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));

    return MyTickets(
      passes: passes,
      screenings: screenings,
      orderCount: orders.length,
    );
  }

  void dispose() => loadCommand.dispose();
}
