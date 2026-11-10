import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

/// Page shows when servers are offline
class Error500 extends StatelessWidget {
  @Preview(name: "Error 500")
  const Error500({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [TitleBar(), _content(context), BottomBar()]),
    );
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text("500", style: theme.textTheme.displayLarge),
        Text(
          "Through The Noise is down. Please standby",
          style: theme.textTheme.headlineLarge,
        ),
      ],
    );
  }
}
