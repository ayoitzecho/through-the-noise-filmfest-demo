import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:through_the_noise_demo/ui/components/ticket_button.dart';

import '../../data/models/event.dart';
import '../../data/models/seat.dart';
import '../../data/models/seat_map.dart';
import '../../managers/event_manager.dart';
import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import '../router.dart';
import '../theme/festival_colors.dart';

/// Width / height of assets/seat.svg (viewBox 131 x 90).
const _seatAspect = 131 / 90;

/// Demo layout: an aisle runs between this row and the next.
const _aisleAfterRow = 2;

/// Gray from the seat artwork; used for available seats.
const _availableGray = Color(0xFF75787B);

enum SeatStatus {
  available('Available'),
  reserved('Reserved'),
  selected('Selected'),
  handicap('Handicap');

  const SeatStatus(this.label);

  final String label;

  Color color(FestivalColors c) => switch (this) {
    SeatStatus.available => _availableGray,
    SeatStatus.reserved => c.day2, // red
    SeatStatus.selected => c.day3, // yellow
    SeatStatus.handicap => c.day1, // blue
  };
}

class SeatSelectionPage extends WatchingWidget {
  const SeatSelectionPage({super.key, required this.movie});

  final Event movie;

  @override
  Widget build(BuildContext context) {
    callOnce((_) => di<EventManager>().loadSeatMapCommand.run(movie.id));

    registerHandler(
      select: (EventManager m) => m.loadSeatMapCommand.errors,
      handler: (context, error, _) {
        if (error == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not load seats')));
      },
    );

    // Seats picked on this page. createOnce keeps one notifier for the life
    // of the page and disposes it when the page closes.
    final selection = createOnce(() => ValueNotifier<Set<String>>({}));
    final selectedIds = watch(selection).value;

    registerHandler(
      select: (EventManager m) => m.createTicketCommand.errors,
      handler: (context, error, _) {
        if (error == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage(error.error))),
        );
      },
    );

    // The command notifies only when it completes without an error.
    registerHandler(
      select: (EventManager m) => m.createTicketCommand,
      handler: (context, _, _) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Seats added to cart')));
        context.go(Routes.home);
      },
    );

    final result = watchValue((EventManager m) => m.loadSeatMapCommand.results);

    void toggleSeat(Seat seat) {
      final next = {...selection.value};
      if (!next.remove(seat.id)) next.add(seat.id);
      selection.value = next;
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            TitleBar(),
            _content(context, result, selectedIds, toggleSeat),
            BottomBar(),
          ],
        ),
      ),
    );
  }

  /// Text for a snackbar: drops Dart's "Exception: " prefix.
  static String _errorMessage(Object error) => switch (error) {
    PostgrestException(:final message) => message,
    _ => error.toString().replaceFirst('Exception: ', ''),
  };

  Widget _content(
    BuildContext context,
    CommandResult<String?, SeatMap> result,
    Set<String> selectedIds,
    void Function(Seat) onSeatTap,
  ) {
    final theme = Theme.of(context);

    final Widget seatArea;
    if (result.isRunning) {
      seatArea = const Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      );
    } else if (result.hasError) {
      seatArea = TextButton(
        onPressed: () => di<EventManager>().loadSeatMapCommand.run(movie.id),
        child: const Text('Retry'),
      );
    } else {
      seatArea = _SeatMapView(
        seatMap: result.data ?? SeatMap.empty,
        selectedIds: selectedIds,
        onSeatTap: onSeatTap,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        children: [
          Text("Seat Selection", style: theme.textTheme.displayLarge),
          Text(movie.name, style: theme.textTheme.headlineLarge),
          const SizedBox(height: 32),
          seatArea,
          const SizedBox(height: 32),
          const _SeatLegend(),
          const SizedBox(height: 32),
          // The error snackbar and the success navigation stay in the
          // registerHandlers above; the button only reflects the state.
          TicketButton(
            command: di<EventManager>().createTicketCommand,
            param: (eventId: movie.id, seatIds: selectedIds),
            label: selectedIds.isEmpty
                ? "Add to Cart"
                : "Add ${selectedIds.length} to Cart",
            runningLabel: "Adding...",
            errorLabel: "Try Again",
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Movie screen arc above the seats, followed by the seats in an interlocking
/// pattern (odd-numbered rows shifted right by half a seat). Seats are sized
/// so the whole map fits in the window without scrolling.
class _SeatMapView extends StatelessWidget {
  const _SeatMapView({
    required this.seatMap,
    required this.selectedIds,
    required this.onSeatTap,
  });

  final SeatMap seatMap;
  final Set<String> selectedIds;
  final void Function(Seat) onSeatTap;

  @override
  Widget build(BuildContext context) {
    final seats = seatMap.seats;
    if (seats.isEmpty) return const Text('No seats for this location.');

    final colors = Theme.of(context).extension<FestivalColors>()!;

    // Group by row number, then index each row by position.
    final rows = <int, Map<int, Seat>>{};
    for (final seat in seats) {
      final rowNum = int.tryParse(seat.row) ?? 0;
      (rows[rowNum] ??= {})[seat.position] = seat;
    }
    final rowNums = rows.keys.toList()..sort();
    final positions = seats.map((s) => s.position);
    final minPos = positions.reduce((a, b) => min(a, b));
    final maxPos = positions.reduce((a, b) => max(a, b));
    final columns = maxPos - minPos + 1;

    // Leave room for the title bar, headings, legend and button. The map
    // gets about 55% of the window's height.
    final heightBudget = MediaQuery.sizeOf(context).height * 0.55;

    // The aisle takes one row's worth of height, if the theater has rows
    // on both sides of it.
    final hasAisle =
        rowNums.any((r) => r <= _aisleAfterRow) &&
        rowNums.any((r) => r > _aisleAfterRow);
    final rowSlots = rowNums.length + (hasAisle ? 1 : 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        // One "cell" per seat; half a cell extra for the shifted rows.
        final cellByWidth = constraints.maxWidth / (columns + 0.5);
        final cellByHeight = heightBudget / rowSlots * _seatAspect;
        final cell = cellByWidth < cellByHeight ? cellByWidth : cellByHeight;
        final seatWidth = cell * 0.85;
        final rowHeight = cell / _seatAspect;
        final mapWidth = cell * (columns + 0.5);

        return Column(
          children: [
            CustomPaint(
              size: Size(mapWidth, cell * 1.2),
              painter: _ScreenArcPainter(color: colors.day1),
            ),
            SizedBox(height: cell * 0.5),
            for (final rowNum in rowNums) ...[
              // Aisle: an empty row's height before the first row past it.
              if (hasAisle &&
                  rowNum == rowNums.firstWhere((r) => r > _aisleAfterRow))
                SizedBox(height: rowHeight),
              SizedBox(
                width: mapWidth,
                height: rowHeight,
                child: Row(
                  children: [
                    if (rowNum.isOdd) SizedBox(width: cell / 2),
                    for (int p = minPos; p <= maxPos; p++)
                      SizedBox(
                        width: cell,
                        child: switch (rows[rowNum]![p]) {
                          final seat? => Center(
                            child: _SeatButton(
                              width: seatWidth,
                              status: _statusOf(seat),
                              onTap: seatMap.isReserved(seat)
                                  ? null
                                  : () => onSeatTap(seat),
                            ),
                          ),
                          null => null, // gap: no seat at this position
                        },
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  SeatStatus _statusOf(Seat seat) {
    if (seatMap.isReserved(seat)) return SeatStatus.reserved;
    if (selectedIds.contains(seat.id)) return SeatStatus.selected;
    if (seat.isHandicap) return SeatStatus.handicap;
    return SeatStatus.available;
  }
}

/// A tappable seat. Hovering tints it yellow as a preview only; its
/// [status] (and so the selection) changes only when it is tapped.
/// A null [onTap] (reserved seats) disables both tap and hover.
class _SeatButton extends StatefulWidget {
  const _SeatButton({
    required this.width,
    required this.status,
    required this.onTap,
  });

  final double width;
  final SeatStatus status;
  final VoidCallback? onTap;

  @override
  State<_SeatButton> createState() => _SeatButtonState();
}

class _SeatButtonState extends State<_SeatButton> {
  bool _hovered = false;

  @override
  void didUpdateWidget(_SeatButton old) {
    super.didUpdateWidget(old);
    // A seat that became reserved should drop any hover tint.
    if (widget.onTap == null) _hovered = false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<FestivalColors>()!;
    final shown = _hovered ? SeatStatus.selected : widget.status;

    return InkWell(
      onTap: widget.onTap,
      onHover: widget.onTap == null
          ? null
          : (hovered) => setState(() => _hovered = hovered),
      // Only the seat itself changes color; no Material highlight box.
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: _SeatIcon(width: widget.width, color: shown.color(colors)),
    );
  }
}

class _SeatIcon extends StatelessWidget {
  const _SeatIcon({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/seat.svg',
      width: width,
      height: width / _seatAspect,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Curved line representing the movie screen.
class _ScreenArcPainter extends CustomPainter {
  const _ScreenArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height * 0.15;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(stroke, size.height - stroke)
      ..quadraticBezierTo(
        size.width / 2,
        -size.height + stroke * 2,
        size.width - stroke,
        size.height - stroke,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ScreenArcPainter old) => old.color != color;
}

/// Color key: a circle per seat status with its label underneath, spread
/// across the row.
class _SeatLegend extends StatelessWidget {
  const _SeatLegend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<FestivalColors>()!;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final status in SeatStatus.values)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: status.color(colors),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(status.label, style: theme.textTheme.bodyLarge),
              ],
            ),
        ],
      ),
    );
  }
}
