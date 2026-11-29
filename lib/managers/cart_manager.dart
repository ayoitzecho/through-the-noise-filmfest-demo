import 'package:flutter/foundation.dart';
import 'package:flutter_it/flutter_it.dart';

import '../data/models/cart.dart';
import '../data/models/cart_line.dart';
import '../data/models/product.dart';
import '../data/models/reserved_ticket.dart';
import '../data/repos/cart_repository.dart';
import 'auth_manager.dart';

/// The signed-in user's cart.
///
/// The cart is `cart_item` rows, each a product: a pass, or the
/// `seat_type` product of one reserved seat. Seat products are matched to
/// the user's reserved tickets so each movie shows its seat numbers.
class CartManager {
  CartManager({CartRepository? repo, AuthManager? auth})
    : _repo = repo ?? di<CartRepository>(),
      _auth = auth ?? di<AuthManager>();

  final CartRepository _repo;
  final AuthManager _auth;

  final _contents = ValueNotifier<CartContents>(CartContents.empty);

  /// The latest cart. Every command below refreshes it.
  ValueListenable<CartContents> get contents => _contents;

  late final loadCartCommand = Command.createAsyncNoParamNoResult(
    () async => _contents.value = await _fetch(),
  );

  /// Adds one of the pass named by the param (e.g. "Signal") to the cart.
  /// Signs the visitor in anonymously first if they aren't yet.
  late final addPassCommand = Command.createAsyncNoResult<String>((
    passName,
  ) async {
    // The background sign-in may have failed or still be running; this
    // waits for it or retries, and throws a readable error.
    await _auth.ensureSignedIn();
    (await _repo.addPass(passName)).getOrThrow();
    _contents.value = await _fetch();
  });

  /// Sets how many of a pass are in the cart by adding or removing rows.
  late final setPassQuantityCommand =
      Command.createAsyncNoResult<({PassLine line, int quantity})>((p) async {
        final change = p.quantity - p.line.quantity;
        if (change > 0) {
          (await _repo.addCartItems(
            _contents.value.cartId!,
            List.filled(change, p.line.product.id),
          )).getOrThrow();
        } else if (change < 0) {
          (await _repo.deleteCartItems(
            p.line.cartItemIds.take(-change).toList(),
          )).getOrThrow();
        }
        _contents.value = await _fetch();
      });

  /// Removes a line. A movie also releases its reserved seats.
  late final removeLineCommand = Command.createAsyncNoResult<CartLine>((
    line,
  ) async {
    final result = switch (line) {
      MovieLine(:final ticketId) => await _repo.removeTicket(
        ticketId,
        line.cartItemIds,
      ),
      _ => await _repo.deleteCartItems(line.cartItemIds),
    };
    result.getOrThrow();
    _contents.value = await _fetch();
  });

  Future<CartContents> _fetch() async {
    final cart = (await _repo.getCart()).getOrThrow();
    final hasSeats = cart.items.any((i) => i.product?.kind != ProductKind.pass);
    final tickets = hasSeats
        ? (await _repo.getReservedTickets()).getOrThrow()
        : const <ReservedTicket>[];
    return buildContents(cart, tickets);
  }

  /// Turns cart items into the lines the cart page shows, in this order:
  /// 1. passes, by name (cart items have no timestamp to sort by);
  /// 2. movies, oldest reservation first;
  /// 3. seat products no ticket accounts for.
  ///
  /// A ticket becomes a movie line only if the cart has a seat product for
  /// every one of its seats. Newest tickets are matched first, so older,
  /// already-purchased tickets (whose cart items are gone) are left out.
  @visibleForTesting
  static CartContents buildContents(Cart cart, List<ReservedTicket> tickets) {
    final products = <String, Product>{};
    final passItems = <String, List<String>>{}; // productId -> cart item IDs
    final seatItems = <String, List<String>>{};
    for (final item in cart.items) {
      final product = item.product;
      if (product == null) continue; // product row not readable
      products[product.id] = product;
      final bucket = product.kind == ProductKind.pass ? passItems : seatItems;
      (bucket[product.id] ??= []).add(item.id);
    }

    final newestFirst = [...tickets]
      ..sort((a, b) {
        // Unknown times last here too, not first.
        if (a.reservedAt == null || b.reservedAt == null) {
          return _compareTimes(a.reservedAt, b.reservedAt);
        }
        return b.reservedAt!.compareTo(a.reservedAt!);
      });
    final movies = <MovieLine>[];
    for (final ticket in newestFirst) {
      final needed = [for (final s in ticket.seats) s.seatType?.productId];
      if (needed.isEmpty || needed.contains(null)) continue;

      final counts = <String, int>{};
      for (final id in needed) {
        counts[id!] = (counts[id] ?? 0) + 1;
      }
      final covered = counts.entries.every(
        (e) => (seatItems[e.key]?.length ?? 0) >= e.value,
      );
      if (!covered) continue;

      movies.add(
        MovieLine(
          ticketId: ticket.id,
          event: ticket.event,
          seats: ticket.seats,
          reservedAt: ticket.reservedAt,
          cartItemIds: [for (final id in needed) seatItems[id]!.removeLast()],
          totalCents: needed.fold(
            0,
            (sum, id) => sum + products[id]!.priceCents,
          ),
        ),
      );
    }
    movies.sort((a, b) => _compareTimes(a.reservedAt, b.reservedAt));

    final passes = [
      for (final e in passItems.entries)
        PassLine(
          product: products[e.key]!,
          cartItemIds: e.value,
          totalCents: products[e.key]!.priceCents * e.value.length,
        ),
    ]..sort((a, b) => a.product.name.compareTo(b.product.name));

    final unmatched = [
      for (final e in seatItems.entries)
        if (e.value.isNotEmpty)
          UnmatchedSeatLine(
            product: products[e.key]!,
            cartItemIds: e.value,
            totalCents: products[e.key]!.priceCents * e.value.length,
          ),
    ];

    return CartContents(
      cartId: cart.id,
      lines: [...passes, ...movies, ...unmatched],
    );
  }

  /// Earliest first; unknown times sort last.
  static int _compareTimes(DateTime? a, DateTime? b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  void dispose() {
    loadCartCommand.dispose();
    addPassCommand.dispose();
    setPassQuantityCommand.dispose();
    removeLineCommand.dispose();
    _contents.dispose();
  }
}
