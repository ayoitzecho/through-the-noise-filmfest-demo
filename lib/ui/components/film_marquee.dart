import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:marqueer/marqueer.dart';

import '../../data/models/event.dart';
import '../../managers/event_manager.dart';

/// Every film's cover image in one row that scrolls right to left, without
/// end, at a steady speed (120 px/s by default). Built on the `marqueer`
/// package.
///
/// It's purely decorative: the covers aren't clickable, and hovering or
/// touching doesn't stop it. With the system's "reduce motion" setting on,
/// it doesn't move.
class FilmMarquee extends WatchingWidget {
  const FilmMarquee({super.key, this.height = 560, this.pixelsPerSecond = 120});

  /// Height of the cover images, and so of the strip.
  final double height;

  /// Scroll speed in pixels per second.
  final double pixelsPerSecond;

  @override
  Widget build(BuildContext context) {
    // Shared with the tickets page; loads once per visit to this page.
    callOnce((_) => di<EventManager>().loadMoviesCommand.run());
    final result = watchValue((EventManager m) => m.loadMoviesCommand.results);
    final movies = result.data ?? const <Event>[];

    if (movies.isEmpty) {
      return SizedBox(
        height: height,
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

    return Semantics(
      label: 'Festival films',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Marqueer.builder(
          pps: pixelsPerSecond,
          autoStart: true,
          // Decorative: touching or dragging it doesn't pause it.
          interaction: false,
          // No itemCount: the covers repeat forever.
          itemBuilder: (context, index) =>
              _cover(movies[index % movies.length]),
          separatorBuilder: (_, _) => const SizedBox(width: 1),
        ),
      ),
    );
  }

  Widget _cover(Event movie) {
    final imageUrl = movie.screening?.imageUrl;
    const fallback = 'assets/movie_social_dilemma.png';
    return imageUrl == null
        ? Image.asset(fallback, height: height)
        : Image.network(
            imageUrl,
            height: height,
            errorBuilder: (_, _, _) => Image.asset(fallback, height: height),
          );
  }
}
