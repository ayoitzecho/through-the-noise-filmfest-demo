import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

class MovieOverview extends StatelessWidget {
  const MovieOverview({super.key});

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
        Text("The Social Dilemma", style: theme.textTheme.displayLarge),
        Image.asset("movie_social_dilemma.png"),
        Text("Jeff Orlowski-Yang", style: theme.textTheme.headlineLarge),
        Text("Genre: Documentary", style: theme.textTheme.headlineLarge),
        Text("Run time: 94 minutes", style: theme.textTheme.headlineLarge),
        Text("Lorem ipsum...", style: theme.textTheme.bodyLarge),
        SizedBox(height: 64.0),
        Text(
          "Friday, 03/27, 6:00 PM IPIC Theater",
          style: theme.textTheme.headlineLarge,
        ),
        ElevatedButton(onPressed: () {}, child: Text("Buy Tickets")),
      ],
    );
  }
}
