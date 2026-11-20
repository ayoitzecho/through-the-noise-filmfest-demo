import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../data/models/event.dart';
import '../../data/models/festival_schedule.dart';
import '../../managers/event_manager.dart';
import '../../utils/festival_time.dart';
import '../screens/movie_overview.dart';
import '../theme/festival_colors.dart';

/// Festival schedule: one row per day, with the date on the left and that
/// day's events on the right.
class Schedule extends WatchingWidget {
  const Schedule({super.key});

  @override
  Widget build(BuildContext context) {
    callOnce((_) => di<EventManager>().loadScheduleCommand.run());

    registerHandler(
      select: (EventManager m) => m.loadScheduleCommand.errors,
      handler: (context, error, _) {
        if (error == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load the schedule')),
        );
      },
    );

    final result = watchValue(
      (EventManager m) => m.loadScheduleCommand.results,
    );

    if (result.isRunning) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (result.hasError) {
      return Center(
        child: TextButton(
          onPressed: di<EventManager>().loadScheduleCommand.run,
          child: const Text('Retry'),
        ),
      );
    }

    final days = (result.data ?? FestivalSchedule.empty).days;
    final colors = Theme.of(context).extension<FestivalColors>()!;

    return Column(
      children: [
        for (var i = 0; i < days.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ScheduleDayRow(day: days[i], color: colors.dayColor(i)),
          ),
      ],
    );
  }
}

class _ScheduleDayRow extends StatelessWidget {
  const _ScheduleDayRow({required this.day, required this.color});

  final ScheduleDay day;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<FestivalColors>()!;

    // One table row per day: the date cell uses `fill` so it stretches to the
    // height of the events column, which sizes the row. Unlike IntrinsicHeight,
    // this needs no extra measuring pass.
    return Table(
      columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(3)},
      children: [
        TableRow(
          children: [
            TableCell(
              verticalAlignment: TableCellVerticalAlignment.fill,
              child: Container(
                color: color,
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                child: Text(
                  formatFestivalDay(day.date),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: colors.onDay,
                  ),
                ),
              ),
            ),
            Column(
              children: [
                for (final event in day.events) _ScheduleItem(event: event),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// One event row. ExpansionTile supplies the rotating arrow, the expand and
/// collapse animation, and the open/closed state.
class _ScheduleItem extends StatelessWidget {
  const _ScheduleItem({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<FestivalColors>()!;
    final description = event.description;
    final textStyle = theme.textTheme.headlineSmall?.copyWith(
      color: colors.onScheduleItem,
    );

    return ExpansionTile(
      // The key keeps each tile's open/closed state with its event.
      key: PageStorageKey(event.id),
      title: Row(
        children: [
          Expanded(flex: 3, child: Text(event.name, style: textStyle)),
          Expanded(
            flex: 2,
            child: Text(formatFestivalTime(event.startsAt), style: textStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(event.location?.name ?? 'TBA', style: textStyle),
          ),
        ],
      ),
      backgroundColor: colors.scheduleItem,
      collapsedBackgroundColor: colors.scheduleItem,
      iconColor: colors.onScheduleItem,
      collapsedIconColor: colors.onScheduleItem,
      // ExpansionTile draws divider lines when open by default; remove them.
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          description == null || description.isEmpty
              ? 'No description provided.'
              : description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onScheduleItem,
          ),
        ),
        // Only movies have an overview page to link to.
        if (event.isMovie) ...[
          const SizedBox(height: 8.0),
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MovieOverview(movie: event),
                ),
              );
            },
            child: Text(
              "Learn more",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF0000FF),
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF0000FF),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
