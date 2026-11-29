import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';
import 'package:marqueer/marqueer.dart';

import '../../data/models/event.dart';
import '../../managers/event_manager.dart';
import '../router.dart';

/// Every film's cover image in one row that scrolls on its own, like the
/// `TextScroll` ticker in the title bar: right to left, endlessly, at the
/// same speed (80 px/s by default). Built on the `marqueer` package.
///
/// - Hovering pauses it, so a cover can be clicked; clicking opens that
///   film's page.
/// - Touching or dragging it pauses it too; it carries on (still right to
///   left) 3 seconds after.
/// - With the system's "reduce motion" setting on, it doesn't start.
class FilmMarquee extends WatchingStatefulWidget {
  const FilmMarquee({super.key, this.height = 560, this.pixelsPerSecond = 160});

  /// Height of the cover images, and so of the strip.
  final double height;

  /// Scroll speed. 80 matches `TextScroll`'s default.
  final double pixelsPerSecond;

  @override
  State<FilmMarquee> createState() => _FilmMarqueeState();
}

class _FilmMarqueeState extends State<FilmMarquee> {
  final _controller = MarqueerController();

  @override
  Widget build(BuildContext context) {
    // Shared with the tickets page; loads once per visit to this page.
    callOnce((_) => di<EventManager>().loadMoviesCommand.run());
    final result = watchValue((EventManager m) => m.loadMoviesCommand.results);
    final movies = result.data ?? const <Event>[];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (movies.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: result.isRunning
              ? const CircularProgressIndicator()
              : result.hasError
              ? TextButton(
                  onPressed: di<EventManager>().loadMoviesCommand.run,
                  child: const Text('Retry'),
                )
              : const SizedBox.shrink(),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => _controller.stop(),
      onExit: (_) {
        if (!reduceMotion) _controller.start();
      },
      child: SizedBox(
        height: widget.height,
        child: Marqueer.builder(
          controller: _controller,
          pps: widget.pixelsPerSecond,
          autoStart: !reduceMotion,
          // Dragging pauses it but mustn't flip it to left-to-right.
          interactionsChangesAnimationDirection: false,
          // No itemCount: the covers repeat forever.
          itemBuilder: (context, index) =>
              _cover(context, movies[index % movies.length]),
          separatorBuilder: (_, _) => const SizedBox(width: 24),
        ),
      ),
    );
  }

  Widget _cover(BuildContext context, Event movie) {
    final imageUrl = movie.screening?.imageUrl;
    const fallback = 'assets/movie_social_dilemma.png';
    final cover = imageUrl == null
        ? Image.asset(fallback, height: widget.height)
        : Image.network(
            imageUrl,
            height: widget.height,
            errorBuilder: (_, _, _) =>
                Image.asset(fallback, height: widget.height),
          );

    return Semantics(
      button: true,
      label: movie.name,
      child: InkWell(
        onTap: () => context.go(Routes.movie(movie.id), extra: movie),
        child: cover,
      ),
    );
  }
}
