import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:go_router/go_router.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import '../router.dart';

/// Page shows when user navigates to an invalid page
class Error404 extends StatelessWidget {
  @Preview(name: "Error 404")
  const Error404({super.key});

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
        Text("404", style: theme.textTheme.displayLarge),
        Text("Page not found", style: theme.textTheme.headlineLarge),
        ElevatedButton(
          onPressed: () => context.go(Routes.home),
          child: Text("Go back home"),
        ),
      ],
    );
  }
}
