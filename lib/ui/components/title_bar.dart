import 'package:flutter/material.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:through_the_noise_demo/ui/screens/cart_page.dart';
import 'package:through_the_noise_demo/ui/screens/events_page.dart';
import 'package:through_the_noise_demo/ui/screens/schedule_page.dart';

import '../screens/about_page.dart';
import '../screens/home_page.dart';
import '../screens/tickets_page.dart';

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
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (context) => HomePage()),
                    );
                  },
                  child: Image.asset('logo_image.png', height: 120),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => AboutPage(),
                      ),
                    );
                  },
                  child: Text("About", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => EventsPage(),
                      ),
                    );
                  },
                  child: Text("Events", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => SchedulePage(),
                      ),
                    );
                  },
                  child: Text("Schedule", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => TicketsPage(),
                      ),
                    );
                  },
                  child: Text("Tickets", style: theme.textTheme.titleLarge),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (context) => CartPage()),
                    );
                  },
                  child: Icon(Icons.shopping_cart),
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
