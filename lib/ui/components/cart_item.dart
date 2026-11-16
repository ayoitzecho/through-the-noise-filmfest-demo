import 'package:flutter/material.dart';

import 'number_spinner.dart';

/// A single line item in the cart: product image, quantity controls,
/// title and price.
class CartItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final double price;
  final int initialQuantity;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onRemove;

  const CartItem({
    super.key,
    required this.imagePath,
    required this.title,
    required this.price,
    this.initialQuantity = 1,
    this.onQuantityChanged,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Column(
          children: [
            SizedBox(width: 256, height: 256, child: Image.asset(imagePath)),
            Text("Quantity"),
            NumberSpinner(
              initialValue: initialQuantity,
              onChanged: onQuantityChanged,
            ),
            TextButton(onPressed: onRemove, child: Text("Remove")),
          ],
        ),
        Column(
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                Text(
                  "\$${price.toStringAsFixed(2)}",
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
