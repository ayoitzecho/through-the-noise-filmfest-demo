import 'package:flutter_test/flutter_test.dart';
import 'package:through_the_noise_demo/data/models/cart.dart';
import 'package:through_the_noise_demo/data/models/cart_line.dart';
import 'package:through_the_noise_demo/data/models/event.dart';
import 'package:through_the_noise_demo/data/models/product.dart';
import 'package:through_the_noise_demo/data/models/reserved_ticket.dart';
import 'package:through_the_noise_demo/data/models/seat.dart';
import 'package:through_the_noise_demo/managers/cart_manager.dart';

const broadcast = Product(
  id: 'p-broadcast',
  name: 'Broadcast Pass',
  priceCents: 9000,
  kind: ProductKind.pass,
);
const signal = Product(
  id: 'p-signal',
  name: 'Signal Pass',
  priceCents: 6500,
  kind: ProductKind.pass,
);
const priority = Product(
  id: 'p-priority',
  name: 'Priority Seating',
  priceCents: 1500,
  kind: ProductKind.seat,
);
const standard = Product(
  id: 'p-standard',
  name: 'Standard Seating',
  priceCents: 1200,
  kind: ProductKind.seat,
);

int _item = 0;
CartItem item(Product p) =>
    CartItem(id: 'ci-${_item++}', productId: p.id, product: p);

Seat seat(int row, int position, Product product) => Seat(
  id: 's-$row-$position',
  row: '$row',
  position: position,
  isHandicap: false,
  seatType: SeatType(id: 'st-${product.id}', name: 'x', productId: product.id),
);

ReservedTicket ticket(String id, DateTime? at, List<Seat> seats) =>
    ReservedTicket(
      id: id,
      reservedAt: at,
      seats: seats,
      event: Event(
        id: 'e-$id',
        name: 'Movie $id',
        startsAt: DateTime.utc(2026, 11, 27),
        locationId: 'l',
        eventTypeId: 't',
      ),
    );

void main() {
  test('orders passes, then movies oldest-first, then unmatched seats', () {
    final cart = Cart(
      id: 'c',
      items: [
        item(priority), // seat for the newer movie
        item(signal),
        item(standard), // seats for the older movie
        item(standard),
        item(broadcast),
        item(priority), // no ticket accounts for this one
      ],
    );
    final tickets = [
      ticket('new', DateTime.utc(2026, 11, 21, 2), [seat(1, 4, priority)]),
      ticket('old', DateTime.utc(2026, 11, 21, 1), [
        seat(3, 8, standard),
        seat(3, 7, standard),
      ]),
    ];

    final lines = CartManager.buildContents(cart, tickets).lines;

    expect(lines.map((l) => l.title), [
      'Broadcast Pass',
      'Signal Pass',
      'Movie old',
      'Movie new',
      'Priority Seating',
    ]);
    final old = lines[2] as MovieLine;
    expect(old.seatLabel, 'Row 3 Seat 7, Row 3 Seat 8');
    expect(old.totalCents, 2400);
    expect(old.cartItemIds, hasLength(2));
    expect(lines.last, isA<UnmatchedSeatLine>());
  });

  test('a pass bought twice is one line with quantity 2', () {
    final cart = Cart(id: 'c', items: [item(signal), item(signal)]);

    final contents = CartManager.buildContents(cart, const []);

    final line = contents.lines.single as PassLine;
    expect(line.quantity, 2);
    expect(line.totalCents, 13000);
    expect(contents.subtotalCents, 13000);
  });

  test('a ticket without cart items for every seat is not in the cart', () {
    // E.g. already purchased: its cart items were cleared at checkout.
    final cart = Cart(id: 'c', items: [item(standard)]);
    final tickets = [
      ticket('paid', DateTime.utc(2026, 11, 20), [
        seat(3, 1, standard),
        seat(3, 2, standard),
      ]),
    ];

    final lines = CartManager.buildContents(cart, tickets).lines;

    expect(lines.single, isA<UnmatchedSeatLine>());
  });

  test('newest ticket claims the cart items when two compete', () {
    final cart = Cart(id: 'c', items: [item(standard)]);
    final tickets = [
      ticket('older', DateTime.utc(2026, 11, 20), [seat(4, 1, standard)]),
      ticket('newer', DateTime.utc(2026, 11, 21), [seat(4, 2, standard)]),
    ];

    final line = CartManager.buildContents(cart, tickets).lines.single;

    expect((line as MovieLine).ticketId, 'newer');
  });

  test('tickets with no seats are skipped', () {
    final cart = Cart(id: 'c', items: [item(standard)]);
    final tickets = [ticket('empty', DateTime.utc(2026, 11, 21), const [])];

    final lines = CartManager.buildContents(cart, tickets).lines;

    expect(lines.single, isA<UnmatchedSeatLine>());
  });
}
