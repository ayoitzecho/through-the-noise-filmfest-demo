import 'event.dart';
import 'product.dart';
import 'seat.dart';

/// One row on the cart page. Each line owns the `cart_item` rows it was
/// built from ([cartItemIds]), so changing or removing it edits those rows.
sealed class CartLine {
  const CartLine({required this.cartItemIds, required this.totalCents});

  final List<String> cartItemIds;
  final int totalCents;

  String get title;
}

/// A pass. Several of the same pass are several `cart_item` rows, shown as
/// one line with a quantity.
final class PassLine extends CartLine {
  const PassLine({
    required this.product,
    required super.cartItemIds,
    required super.totalCents,
  });

  final Product product;

  int get quantity => cartItemIds.length;

  @override
  String get title => product.name;
}

/// The seats reserved for one movie. Each seat is a `cart_item` for its
/// seat type's product. Quantity is fixed: the seats are the quantity.
final class MovieLine extends CartLine {
  const MovieLine({
    required this.ticketId,
    required this.event,
    required this.seats,
    required this.reservedAt,
    required super.cartItemIds,
    required super.totalCents,
  });

  final String ticketId;
  final Event event;
  final List<Seat> seats;
  final DateTime? reservedAt;

  @override
  String get title => event.name;

  /// e.g. "Row 3 Seat 7, Row 3 Seat 8", in seat order.
  String get seatLabel {
    final sorted = [...seats]
      ..sort((a, b) {
        final byRow = (int.tryParse(a.row) ?? 0).compareTo(
          int.tryParse(b.row) ?? 0,
        );
        return byRow != 0 ? byRow : a.position.compareTo(b.position);
      });
    return sorted.map((s) => 'Row ${s.row} Seat ${s.position}').join(', ');
  }
}

/// Seat products in the cart that no reserved ticket accounts for, e.g. if
/// the ticket was deleted. Shown so the total still adds up.
final class UnmatchedSeatLine extends CartLine {
  const UnmatchedSeatLine({
    required this.product,
    required super.cartItemIds,
    required super.totalCents,
  });

  final Product product;

  @override
  String get title => product.name;
}

/// Everything the cart page shows.
class CartContents {
  const CartContents({required this.cartId, required this.lines});

  static const empty = CartContents(cartId: null, lines: []);

  /// Null until the user's first item creates their cart.
  final String? cartId;
  final List<CartLine> lines;

  int get subtotalCents => lines.fold(0, (sum, l) => sum + l.totalCents);

  /// Seats count individually; a pass line counts its quantity.
  int get itemCount => lines.fold(0, (sum, l) => sum + l.cartItemIds.length);
}
