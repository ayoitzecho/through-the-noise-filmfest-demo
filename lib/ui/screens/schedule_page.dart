import 'package:flutter/material.dart';
import 'package:through_the_noise_demo/ui/components/schedule.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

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
        children: [
          Text("Schedule", style: theme.textTheme.displayLarge),
          Schedule(),
        ],
      ),
    );
  }
}
