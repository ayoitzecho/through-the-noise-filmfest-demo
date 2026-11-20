import 'package:flutter/material.dart';
import 'package:through_the_noise_demo/ui/components/ticket_button.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

class SeatSelectionPage extends StatelessWidget {
  const SeatSelectionPage({super.key});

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
    return Column(
      children: [
        Text("Seat Selection", style: theme.textTheme.displayLarge),
        Text("[Movie Title]", style: theme.textTheme.headlineLarge),
        // Movie screen (blue arc)
        // Seatmap (should display on entire web page, without scrolling)
        // Seat color mappings: (gray = available, red = reserved, yellow = selected, blue = available, handicap)
        ticketButton("Add to Cart", () {
          // Waits for seat to be added to user's cart (remotely)
          // SUCCESS: Navigates to home page
          // FAILURE: Display error message (empty selection, database error)
        }),
      ],
    );
  }
}
