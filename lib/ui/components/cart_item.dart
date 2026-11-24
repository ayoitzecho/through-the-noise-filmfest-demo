import 'package:flutter/material.dart';

import 'number_spinner.dart';

/// One line in the cart: image, title, optional detail (e.g. seat numbers),
/// price, and controls.
///
/// The quantity control appears only when [quantity] is given; movie
/// tickets leave it out because their seats are their quantity.
class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.image,
    required this.title,
    required this.price,
    this.detail,
    this.quantity,
    this.onQuantityChanged,
    this.onRemove,
  });

  final Widget image;
  final String title;
  final String price;
  final String? detail;
  final int? quantity;
  final ValueChanged<int>? onQuantityChanged;

  /// Null disables the button (e.g. while the cart is updating).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quantity = this.quantity;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(width: 256, height: 256, child: image),
              if (quantity != null) ...[
                const Text("Quantity"),
                NumberSpinner(
                  // Rebuild from the saved quantity after each update.
                  key: ValueKey(quantity),
                  min: 1,
                  initialValue: quantity,
                  onChanged: onQuantityChanged,
                ),
              ],
              TextButton(onPressed: onRemove, child: const Text("Remove")),
            ],
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                    Text(price, style: theme.textTheme.titleLarge),
                  ],
                ),
                if (detail != null) ...[
                  const SizedBox(height: 8),
                  Text(detail!, style: theme.textTheme.bodyLarge),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
