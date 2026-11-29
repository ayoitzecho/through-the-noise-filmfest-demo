import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:text_scroll/text_scroll.dart';

import '../router.dart';

class TitleBar extends StatelessWidget {
  const TitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: .spaceEvenly,
              children: [
                InkWell(
                  onTap: () {
                    context.go(Routes.home);
                  },
                  child: Image.asset('logo_image.png', height: 120),
                ),
                InkWell(
                  onTap: () {
                    context.go(Routes.about);
                  },
                  child: Text("About", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    context.go(Routes.events);
                  },
                  child: Text("Events", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    context.go(Routes.schedule);
                  },
                  child: Text("Schedule", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    context.go(Routes.tickets);
                  },
                  child: Text("Tickets", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    context.go(Routes.cart);
                  },
                  child: Image.asset(
                    'assets/cart_icon.png',
                    height: 64,
                    semanticLabel: 'Cart',
                    errorBuilder: (_, _, _) => const Icon(Icons.shopping_cart),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(color: theme.colorScheme.secondary),
          child: TextScroll(
            "Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • Breaking News • Misinformation • Deep Fakes • ",
            style: theme.textTheme.labelLarge?.copyWith(fontSize: 24.0),
          ),
        ),
      ],
    );
  }
}
