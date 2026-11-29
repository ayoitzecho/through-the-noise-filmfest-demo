import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/reserved_ticket.dart';
import '../../data/models/seat.dart';
import '../../managers/auth_manager.dart';
import '../../managers/my_tickets_manager.dart';
import '../../utils/festival_time.dart';
import '../components/bottom_bar.dart';
import '../components/festival_ticket.dart';
import '../components/title_bar.dart';
import '../router.dart';

/// The signed-in user's paid passes and screening tickets.
///
/// The sign-in link in an order confirmation email lands here. If that
/// account turns out to have no orders, the link is treated as invalid and
/// the user is sent to the expired-link page.
class MyTicketsPage extends WatchingWidget {
  const MyTicketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch fresh on every visit: an order may have completed since.
    callOnce((_) => di<MyTicketsManager>().loadCommand.run());

    registerHandler(
      select: (MyTicketsManager m) => m.loadCommand,
      handler: (context, tickets, _) {
        final fromEmail =
            di<AuthManager>().emailLinkResult == EmailLinkResult.signedIn;
        if (fromEmail && tickets.orderCount == 0) {
          context.go(Routes.linkExpired);
        }
      },
    );

    final result = watchValue((MyTicketsManager m) => m.loadCommand.results);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [TitleBar(), _content(context, result), BottomBar()],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, CommandResult<void, MyTickets> result) {
    final theme = Theme.of(context);
    final tickets = result.data ?? MyTickets.empty;

    final Widget body;
    if (result.isRunning && tickets.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      );
    } else if (result.hasError) {
      body = Column(
        children: [
          Text(
            "We couldn't load your tickets.",
            style: theme.textTheme.titleLarge,
          ),
          TextButton(
            onPressed: di<MyTicketsManager>().loadCommand.run,
            child: const Text('Try again'),
          ),
        ],
      );
    } else if (tickets.isEmpty) {
      body = _empty(context);
    } else {
      body = Column(
        spacing: 32.0,
        children: [
          if (tickets.passes.isNotEmpty) ...[
            Text("Passes", style: theme.textTheme.headlineLarge),
            _ticketWrap([
              for (final pass in tickets.passes)
                PassTicket(
                  image: AssetImage(_passImage(pass.passName)),
                  festivalDates: festivalDatesLabel,
                  holderName: pass.holderEmail,
                  code: pass.code,
                ),
            ]),
          ],
          if (tickets.screenings.isNotEmpty) ...[
            Text("Screenings", style: theme.textTheme.headlineLarge),
            _ticketWrap([
              for (final ticket in tickets.screenings)
                for (final seat in _sortedSeats(ticket))
                  _movieTicket(ticket, seat),
            ]),
          ],
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 32.0),
      child: Column(
        spacing: 32.0,
        children: [
          Text("My Tickets", style: theme.textTheme.displayLarge),
          body,
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: 8,
      children: [
        Text(
          "You don't have any tickets yet",
          style: theme.textTheme.titleLarge,
        ),
        Text(
          "Already bought tickets? Open them with the link in your order "
          "confirmation email.",
          textAlign: TextAlign.center,
        ),
        TextButton(
          onPressed: () => context.go(Routes.tickets),
          child: const Text("Browse tickets"),
        ),
      ],
    );
  }

  /// One ticket per seat.
  Widget _movieTicket(ReservedTicket ticket, Seat seat) {
    final startsAt = ticket.event.startsAt;
    final poster = ticket.event.screening?.imageUrl;
    return MovieTicket(
      image: poster == null
          ? const AssetImage('assets/movie_social_dilemma.png')
          : NetworkImage(poster),
      date: formatFestivalDay(festivalDay(startsAt)),
      time: formatFestivalTime(startsAt),
      row: seat.row,
      seat: '${seat.position}',
      code:
          'TTN-${ticket.id.substring(0, 8).toUpperCase()}-'
          '${seat.row}-${seat.position}',
    );
  }

  static List<Seat> _sortedSeats(ReservedTicket ticket) =>
      [...ticket.seats]..sort((a, b) {
        final byRow = (int.tryParse(a.row) ?? 0).compareTo(
          int.tryParse(b.row) ?? 0,
        );
        return byRow != 0 ? byRow : a.position.compareTo(b.position);
      });

  /// "Signal" -> assets/pass_signal.png
  static String _passImage(String passName) =>
      'assets/pass_${passName.split(' ').first.toLowerCase()}.png';

  /// Lays tickets out in rows that wrap to fit the screen width.
  Widget _ticketWrap(List<Widget> tickets) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 32.0,
    runSpacing: 32.0,
    children: tickets,
  );
}
