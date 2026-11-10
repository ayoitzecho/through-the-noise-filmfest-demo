import 'dart:ui';

import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import 'movie_overview.dart';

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
          MovieCarousel(),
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
}

class MovieCarousel extends StatefulWidget {
  const MovieCarousel({super.key});

  @override
  State<MovieCarousel> createState() => _MovieCarouselState();
}

class _MovieCarouselState extends State<MovieCarousel> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      // scrollbars: false stops the automatic desktop scrollbar,
      // so you don't get two of them (yours plus the default).
      behavior: const _DragScrollBehavior().copyWith(scrollbars: false),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        // always shown, not only while scrolling
        child: SizedBox(
          height: 600,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 16),
            // room for the thumb
            itemCount: 8,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: _movie(
                Image.asset('movie_social_dilemma.png'),
                "The Social Dilemma",
                "\$15",
                context,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _movie(Image image, String movie, String price, BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (context) => MovieOverview()));
      },
      child: Column(
        children: [
          image,
          Text(movie, style: theme.textTheme.displaySmall),
          Text(price, style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _DragScrollBehavior extends MaterialScrollBehavior {
  const _DragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
