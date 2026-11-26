import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/festival_ticket.dart';
import '../components/title_bar.dart';

/// The signed-in user's screening tickets and passes.
///
/// Shows SAMPLE data for now; replace [_sampleMovieTickets] and
/// [_samplePasses] with the user's tickets once they're loaded.
class MyTicketsPage extends StatelessWidget {
  const MyTicketsPage({super.key});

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
        spacing: 32.0,
        children: [
          Text("My Tickets", style: theme.textTheme.displayLarge),
          Text("Passes", style: theme.textTheme.headlineLarge),
          _ticketWrap([
            for (final p in _samplePasses)
              PassTicket(
                image: p.image,
                festivalDates: p.dates,
                holderName: p.holder,
                code: p.code,
              ),
          ]),
          Text("Screenings", style: theme.textTheme.headlineLarge),
          _ticketWrap([
            for (final t in _sampleMovieTickets)
              MovieTicket(
                image: t.image,
                date: t.date,
                time: t.time,
                row: t.row,
                seat: t.seat,
                code: t.code,
              ),
          ]),
        ],
      ),
    );
  }

  /// Lays tickets out in rows that wrap to fit the screen width.
  Widget _ticketWrap(List<Widget> tickets) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 32.0,
    runSpacing: 32.0,
    children: tickets,
  );
}

// --- Sample data ---------------------------------------------------------

const _samplePasses = [
  (
    image: 'assets/pass_broadcast.png',
    dates: 'March 26–28, 2027',
    holder: 'Alex Rivera',
    code: 'TTN-PASS-000184',
  ),
  (
    image: 'assets/pass_signal.png',
    dates: 'March 26–28, 2027',
    holder: 'Jordan Lee',
    code: 'TTN-PASS-000185',
  ),
];

const _sampleMovieTickets = [
  (
    image: 'assets/movie_social_dilemma.png',
    date: 'Fri 3/26',
    time: '6:00 PM',
    row: 'F',
    seat: '12',
    code: 'TTN-1002-F12',
  ),
  (
    image: 'assets/movie_ex_machina.png',
    date: 'Sat 3/27',
    time: '8:30 PM',
    row: 'C',
    seat: '4',
    code: 'TTN-1003-C04',
  ),
  (
    image: 'assets/movie_truman_show.png',
    date: 'Sun 3/28',
    time: '2:15 PM',
    row: 'H',
    seat: '9',
    code: 'TTN-1004-H09',
  ),
];
