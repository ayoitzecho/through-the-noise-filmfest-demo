import 'package:flutter_test/flutter_test.dart';
import 'package:through_the_noise_demo/data/models/cart.dart';
import 'package:through_the_noise_demo/data/models/event.dart';
import 'package:through_the_noise_demo/data/models/placed_order.dart';
import 'package:through_the_noise_demo/data/models/product.dart';
import 'package:through_the_noise_demo/data/models/reserved_ticket.dart';
import 'package:through_the_noise_demo/data/models/seat.dart';
import 'package:through_the_noise_demo/managers/my_tickets_manager.dart';

const seatProduct = Product(
  id: 'p-seat',
  name: 'Rows 1-2',
  priceCents: 1500,
  kind: ProductKind.seat,
);

const passNames = {'p-signal': 'Signal', 'p-broadcast': 'Broadcast'};

Seat seat(int row, int position) => Seat(
  id: 's-$row-$position',
  row: '$row',
  position: position,
  isHandicap: false,
  seatType: SeatType(id: 'st', name: 'x', productId: seatProduct.id),
);

ReservedTicket ticket(
  String id,
  DateTime startsAt,
  List<Seat> seats, {
  DateTime? reservedAt,
}) => ReservedTicket(
  id: id,
  reservedAt: reservedAt ?? DateTime.utc(2026, 11, 1),
  seats: seats,
  event: Event(
    id: 'e-$id',
    name: 'Movie $id',
    startsAt: startsAt,
    locationId: 'l',
    eventTypeId: 't',
  ),
);

PlacedOrder order(int number, List<String> productIds) => PlacedOrder(
  orderNumber: number,
  email: 'buyer@example.com',
  items: [
    for (final id in productIds)
      OrderItem(productId: id, name: id, priceCents: 0),
  ],
);

void main() {
  test('passes come from order items that are pass products', () {
    final tickets = MyTicketsManager.build(
      [
        order(1001, ['p-signal', 'p-seat']),
        order(1002, ['p-broadcast', 'p-broadcast']),
      ],
      passNames,
      Cart.none,
      const [],
    );

    expect(tickets.passes.map((p) => (p.passName, p.orderNumber)), [
      ('Signal', 1001),
      ('Broadcast', 1002),
      ('Broadcast', 1002),
    ]);
    // Every pass gets its own barcode.
    expect(tickets.passes.map((p) => p.code).toSet().length, 3);
    expect(tickets.orderCount, 2);
  });

  test('screenings still in the cart are unpaid and left out', () {
    // Bought on Nov 1; the unpaid seats were reserved afterwards, so the
    // cart's seat item belongs to them (the cart matches newest first).
    final paid = ticket('paid', DateTime.utc(2027, 3, 27), [seat(1, 1)]);
    final unpaid = ticket('unpaid', DateTime.utc(2027, 3, 26), [
      seat(2, 4),
    ], reservedAt: DateTime.utc(2026, 11, 5));
    final cart = Cart(
      id: 'c',
      items: [
        // The unpaid ticket's one seat is still in the cart.
        CartItem(id: 'ci-1', productId: seatProduct.id, product: seatProduct),
      ],
    );

    final tickets = MyTicketsManager.build(
      [
        order(1001, ['p-seat']),
      ],
      passNames,
      cart,
      [paid, unpaid],
    );

    expect(tickets.screenings.map((t) => t.id), ['paid']);
    expect(tickets.passes, isEmpty);
  });

  test('screenings are sorted soonest first, and seatless ones dropped', () {
    final later = ticket('later', DateTime.utc(2027, 3, 28), [seat(1, 1)]);
    final sooner = ticket('sooner', DateTime.utc(2027, 3, 26), [seat(1, 2)]);
    final empty = ticket('empty', DateTime.utc(2027, 3, 27), const []);

    final tickets = MyTicketsManager.build(
      [
        order(1001, ['p-seat']),
      ],
      passNames,
      Cart.none,
      [later, empty, sooner],
    );

    expect(tickets.screenings.map((t) => t.id), ['sooner', 'later']);
  });

  test('an account with no orders has nothing to show', () {
    final tickets = MyTicketsManager.build(
      const [],
      passNames,
      Cart.none,
      const [],
    );
    expect(tickets.isEmpty, isTrue);
    expect(tickets.orderCount, 0);
  });
}
