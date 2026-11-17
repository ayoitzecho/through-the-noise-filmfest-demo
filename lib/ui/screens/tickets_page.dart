import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../data/models/event.dart';
import '../../managers/event_manager.dart';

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

class MovieCarousel extends WatchingStatefulWidget {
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
    // Load movies the first time this widget builds.
    callOnce((_) => di<EventManager>().loadMoviesCommand.run());

    // Side effect: tell the user when loading fails.
    registerHandler(
      select: (EventManager m) => m.loadMoviesCommand.errors,
      handler: (context, error, _) {
        if (error == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not load movies')));
      },
    );

    // Rebuild whenever loading / data / error state changes.
    final result = watchValue((EventManager m) => m.loadMoviesCommand.results);

    if (result.isRunning) {
      return const SizedBox(
        height: 600,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (result.hasError) {
      return SizedBox(
        height: 600,
        child: Center(
          child: TextButton(
            onPressed: di<EventManager>().loadMoviesCommand.run,
            child: const Text('Retry'),
          ),
        ),
      );
    }

    final movies = result.data ?? const <Event>[];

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
            itemCount: movies.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: _movie(movies[index], context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _movie(Event movie, BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = movie.screening?.imageUrl;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => MovieOverview(movie: movie),
          ),
        );
      },
      child: Column(
        children: [
          imageUrl != null
              ? Image.network(
                  imageUrl,
                  // Fall back to the bundled poster if the download fails.
                  errorBuilder: (context, error, stackTrace) =>
                      Image.network('movie_social_dilemma.png'),
                )
              : Image.asset('movie_social_dilemma.png'),
          Text(movie.name, style: theme.textTheme.displaySmall),
          // TODO: show price once the event query joins its ticket product.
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
