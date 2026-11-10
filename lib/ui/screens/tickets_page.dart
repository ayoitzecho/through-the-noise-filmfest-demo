import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key});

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
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 32.0),
      child: Column(
        children: [
          Text("Passes", style: theme.textTheme.displayLarge),
          Row(
            crossAxisAlignment: .start,
            children: [
              Flexible(
                child: _pass(Image.asset("pass_static.png"), "Static", "\$30", [
                  "2 films of your choice",
                  "General seating",
                ], context),
              ),
              Flexible(
                child: _pass(Image.asset("pass_signal.png"), "Signal", "\$65", [
                  "All films",
                  "Standard seating",
                  "Select Panel and Speaker Access",
                ], context),
              ),
              Flexible(
                child: _pass(
                  Image.asset("pass_broadcast.png"),
                  "Broadcast",
                  "\$95",
                  [
                    "All films",
                    "Priority seating",
                    "All Panel and Speaker Access",
                    "Entry to Opening/Closing Ceremonies",
                  ],
                  context,
                ),
              ),
            ],
          ),
          Text("Tickets", style: theme.textTheme.displayLarge),
          // TODO fix this. Right now, you can scroll, but you need to use SHIFT
          SizedBox(
            height: 480,
            child: CarouselView(
              scrollDirection: .horizontal,
              itemExtent: 240.0,
              itemClipBehavior: .none,
              children: [
                _movie(
                  Image.asset("movie_social_dilemma.png", width: 240.0),
                  "The Social Dilemma",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_great_hack.png", width: 240.0),
                  "The Great Hack",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_nightcrawler.png", width: 240.0),
                  "Nightcrawler",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_ex_machina.png", width: 240.0),
                  "Ex Machina",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_truman_show.png", width: 240.0),
                  "The Truman Show",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_black_mirror.png", width: 240.0),
                  "Black Mirror",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_citizen_four.png", width: 240.0),
                  "CitizenFour",
                  "\$15",
                  context,
                ),
                _movie(
                  Image.asset("movie_digital_disconnect.png", width: 240.0),
                  "Digital Disconnect",
                  "\$15",
                  context,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pass(
    Image image,
    String type,
    String price,
    List<String> perks,
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        image,
        Text(type, style: theme.textTheme.headlineLarge),
        Text(price, style: theme.textTheme.headlineLarge),
        Text("Access to:", style: theme.textTheme.titleLarge),
        Column(
          children: List.generate(perks.length, (index) => Text(perks[index])),
        ),
      ],
    );
  }

  Widget _movie(Image image, String movie, String price, BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        image,
        Text(movie, style: theme.textTheme.displaySmall),
        Text(price, style: theme.textTheme.titleLarge),
      ],
    );
  }
}
