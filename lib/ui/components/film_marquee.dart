import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/event.dart';
import '../../managers/event_manager.dart';
import '../router.dart';

/// Every film's poster and title in one row that scrolls on its own, like
/// the `TextScroll` ticker in the title bar: right to left, endlessly, at
/// the same speed (80 px/s by default).
///
/// - The list repeats without end, so there's no visible jump back.
/// - Hovering pauses it, so a poster can be clicked; clicking opens that
///   film's page.
/// - With the system's "reduce motion" setting on, it doesn't move and can
///   be scrolled by hand instead.
class FilmMarquee extends WatchingStatefulWidget {
  const FilmMarquee({super.key, this.height = 560, this.pixelsPerSecond = 80});

  /// Height of the whole strip, poster plus title.
  final double height;

  /// Scroll speed. 80 matches `TextScroll`'s default.
  final double pixelsPerSecond;

  @override
  State<FilmMarquee> createState() => _FilmMarqueeState();
}

class _FilmMarqueeState extends State<FilmMarquee>
    with SingleTickerProviderStateMixin {
  final _controller = ScrollController();
  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;

  /// Not state that affects the build, so no setState: the ticker reads it.
  bool _hovering = false;

  /// Moves the strip by however far it should have gone since last frame,
  /// so the speed stays even when frames are dropped.
  void _tick(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (_hovering || !_controller.hasClients) return;
    _controller.jumpTo(_controller.offset + widget.pixelsPerSecond * seconds);
  }

  void _setRunning(bool run) {
    if (run && !_ticker.isActive) {
      _lastTick = Duration.zero; // a restarted ticker counts from zero
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Shared with the tickets page; loads once per visit to this page.
    callOnce((_) => di<EventManager>().loadMoviesCommand.run());
    final result = watchValue((EventManager m) => m.loadMoviesCommand.results);
    final movies = result.data ?? const <Event>[];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (movies.isEmpty) {
      _setRunning(false);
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

    _setRunning(!reduceMotion);

    return MouseRegion(
      onEnter: (_) => _hovering = true,
      onExit: (_) => _hovering = false,
      child: SizedBox(
        height: widget.height,
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          // It drives itself; only let people drag it when it's still.
          physics: reduceMotion ? null : const NeverScrollableScrollPhysics(),
          // No itemCount: the films repeat forever.
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(right: 24),
            child: _film(context, movies[index % movies.length]),
          ),
        ),
      ),
    );
  }

  Widget _film(BuildContext context, Event movie) {
    final theme = Theme.of(context);
    final imageUrl = movie.screening?.imageUrl;
    const fallback = 'assets/movie_social_dilemma.png';
    final posterHeight = widget.height - 64; // room for the title
    final poster = imageUrl == null
        ? Image.asset(fallback, height: posterHeight)
        : Image.network(
            imageUrl,
            height: posterHeight,
            errorBuilder: (_, _, _) =>
                Image.asset(fallback, height: posterHeight),
          );

    return InkWell(
      onTap: () => context.go(Routes.movie(movie.id), extra: movie),
      child: Column(
        children: [
          poster,
          const SizedBox(height: 8),
          Text(movie.name, style: theme.textTheme.displaySmall),
        ],
      ),
    );
  }
}
