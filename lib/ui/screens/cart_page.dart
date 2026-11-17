import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/cart_item.dart';
import '../components/ticket_button.dart';
import '../components/title_bar.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [TitleBar(), _content(context), BottomBar()]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(64.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("CART", style: theme.textTheme.displayLarge),
              Text("Order subtotal (2 items): \$110.00"),
            ],
          ),
          _cartItems(context),
          _totalRow(context),
          ticketButton(
            "Purchase Tickets",
            () => {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (context) => CheckoutPage()),
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _cartItems(BuildContext context) {
    return Column(
      children: [
        CartItem(
          imagePath: "pass_broadcast.png",
          title: "Broadcast Pass",
          price: 95.00,
        ),
        CartItem(
          imagePath: "movie_truman_show.png",
          title: "The Truman Show",
          price: 15.00,
        ),
      ],
    );
  }

  Widget _totalRow(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Text("Subtotal", style: theme.textTheme.titleLarge),
            Text("\$110.00", style: theme.textTheme.titleLarge),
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
            Text("\$110.00", style: theme.textTheme.titleLarge),
          ],
        ),
        Divider(),
      ],
    );
  }
}
