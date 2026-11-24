import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../data/models/cart_line.dart';
import '../../data/models/product.dart';
import '../../managers/cart_manager.dart';
import '../components/bottom_bar.dart';
import '../components/cart_item.dart';
import '../components/ticket_button.dart';
import '../components/title_bar.dart';
import '../router.dart';

class CartPage extends WatchingWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch fresh on every visit: seats may have been added since.
    callOnce((_) => di<CartManager>().loadCartCommand.run());

    void showError(CommandError<Object?>? error) {
      if (error == null) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorMessage(error.error))));
    }

    registerHandler(
      select: (CartManager m) => m.loadCartCommand.errors,
      handler: (_, error, _) => showError(error),
    );
    registerHandler(
      select: (CartManager m) => m.setPassQuantityCommand.errors,
      handler: (_, error, _) => showError(error),
    );
    registerHandler(
      select: (CartManager m) => m.removeLineCommand.errors,
      handler: (_, error, _) => showError(error),
    );

    final contents = watchValue((CartManager m) => m.contents);
    final isLoading = watchValue(
      (CartManager m) => m.loadCartCommand.isRunning,
    );
    // Lock the controls while a change is saving, so quantities can't race.
    // Both watches must run on every build (no `||` short-circuit):
    // watch_it relies on the same watch calls in the same order.
    final isChangingQuantity = watchValue(
      (CartManager m) => m.setPassQuantityCommand.isRunning,
    );
    final isRemoving = watchValue(
      (CartManager m) => m.removeLineCommand.isRunning,
    );
    final isSaving = isChangingQuantity || isRemoving;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            TitleBar(),
            _content(context, contents, isLoading, isSaving),
            BottomBar(),
          ],
        ),
      ),
    );
  }

  static String _errorMessage(Object? error) => switch (error) {
    PostgrestException(:final message) => message,
    _ => error.toString().replaceFirst('Exception: ', ''),
  };

  Widget _content(
    BuildContext context,
    CartContents contents,
    bool isLoading,
    bool isSaving,
  ) {
    final theme = Theme.of(context);
    final subtotal = formatCents(contents.subtotalCents);
    final count = contents.itemCount;

    final Widget body;
    if (isLoading && contents.lines.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      );
    } else if (contents.lines.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Text("Your cart is empty", style: theme.textTheme.titleLarge),
            TextButton(
              onPressed: () => context.go(Routes.tickets),
              child: const Text("Browse tickets"),
            ),
          ],
        ),
      );
    } else {
      body = Column(
        children: [
          for (final line in contents.lines) _line(line, isSaving),
          _totalRow(context, subtotal),
          TicketButton.tap(
            label: "Purchase Tickets",
            onTap: () => context.go(Routes.checkout),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(64.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("CART", style: theme.textTheme.displayLarge),
              if (count > 0)
                Text(
                  "Order subtotal ($count ${count == 1 ? 'item' : 'items'}): "
                  "$subtotal",
                ),
            ],
          ),
          body,
        ],
      ),
    );
  }

  Widget _line(CartLine line, bool isSaving) {
    final manager = di<CartManager>();
    final onRemove = isSaving
        ? null
        : () => manager.removeLineCommand.run(line);
    final price = formatCents(line.totalCents);

    return switch (line) {
      PassLine() => CartLineTile(
        key: ValueKey('pass-${line.product.id}'),
        image: _asset(_passImage(line.product.name)),
        title: line.title,
        price: price,
        quantity: line.quantity,
        onQuantityChanged: isSaving
            ? null
            : (q) => manager.setPassQuantityCommand.run((
                line: line,
                quantity: q,
              )),
        onRemove: onRemove,
      ),
      MovieLine() => CartLineTile(
        key: ValueKey('movie-${line.ticketId}'),
        image: _poster(line.event.screening?.imageUrl),
        title: line.title,
        price: price,
        detail:
            "${line.seats.length == 1 ? 'Seat' : 'Seats'}: ${line.seatLabel}",
        onRemove: onRemove,
      ),
      UnmatchedSeatLine() => CartLineTile(
        key: ValueKey('seat-${line.product.id}'),
        image: const Icon(Icons.event_seat, size: 96),
        title: line.title,
        price: price,
        detail:
            "${line.cartItemIds.length} × ${line.product.priceLabel} "
            "(no matching reservation)",
        onRemove: onRemove,
      ),
    };
  }

  /// "Broadcast Pass" -> assets/pass_broadcast.png
  static String _passImage(String name) =>
      'assets/pass_${name.split(' ').first.toLowerCase()}.png';

  static Widget _asset(String path) => Image.asset(
    path,
    errorBuilder: (_, _, _) => const Icon(Icons.confirmation_number, size: 96),
  );

  static Widget _poster(String? url) => url == null
      ? _asset('assets/movie_social_dilemma.png')
      : Image.network(
          url,
          errorBuilder: (_, _, _) => _asset('assets/movie_social_dilemma.png'),
        );

  Widget _totalRow(BuildContext context, String subtotal) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Text("Subtotal", style: theme.textTheme.titleLarge),
            Text(subtotal, style: theme.textTheme.titleLarge),
          ],
        ),
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Text("Estimated Tax", style: theme.textTheme.titleLarge),
            Text("\$0.00", style: theme.textTheme.titleLarge),
          ],
        ),
        Divider(),
        SizedBox(height: 16.0),
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Text(
              "Total",
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: .bold),
            ),
            Text(subtotal, style: theme.textTheme.titleLarge),
          ],
        ),
        Divider(),
      ],
    );
  }
}
