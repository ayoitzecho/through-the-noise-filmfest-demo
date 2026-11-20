import 'package:flutter/material.dart';
import 'package:through_the_noise_demo/data/models/event.dart';
import 'package:through_the_noise_demo/ui/components/ticket_button.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import 'seat_selection_page.dart';

class MovieOverview extends StatelessWidget {
  final Event movie;

  const MovieOverview({super.key, required this.movie});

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
    final screening = movie.screening;
    return Padding(
      padding: const EdgeInsets.all(64.0),
      child: Column(
        children: [
          Text(movie.name, style: theme.textTheme.displayLarge),
          screening?.imageUrl == null
              ? Image.asset("movie_social_dilemma.png")
              : Image.network(screening!.imageUrl!),
          Text(
            screening?.director ?? "Unknown director",
            style: theme.textTheme.headlineLarge,
          ),
          Text(
            "Genre: ${screening?.genre ?? "---"}",
            style: theme.textTheme.headlineLarge,
          ),
          Text(
            "Run time: ${screening?.runtimeMin ?? "---"} minutes",
            style: theme.textTheme.headlineLarge,
          ),
          Text(
            movie.description ?? "No description provided",
            style: theme.textTheme.bodyLarge,
          ),
          SizedBox(height: 64.0),
          Text(
            "${_formatShowtime(movie.startsAt)} ${movie.location?.name ?? "Location TBA"}",
            style: theme.textTheme.headlineLarge,
          ),
          SizedBox(height: 16.0),
          ticketButton("Buy Tickets", () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => SeatSelectionPage(movie: movie),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Formats a start time like "Friday, 03/27, 6:00 PM" in the device's time zone.
  String _formatShowtime(DateTime startsAt) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final t = startsAt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final amPm = t.hour < 12 ? 'AM' : 'PM';
    return '${days[t.weekday - 1]}, ${two(t.month)}/${two(t.day)}, '
        '$hour:${two(t.minute)} $amPm';
  }
}
