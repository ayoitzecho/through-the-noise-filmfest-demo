import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import 'tickets_page.dart';

class PaymentSuccesssPage extends StatelessWidget {
  const PaymentSuccesssPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [TitleBar(), _content(context), BottomBar()]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(64.0),
      child: Column(
        crossAxisAlignment: .center,
        children: [
          Text("Thank you", style: text.displayLarge),
          Text(
            "Through The Noise thanks you for your contribution",
            style: text.titleLarge,
          ),
          const SizedBox(height: 48),
          Text(
            "Confirmation ID: 1001-1001",
            style: text.titleLarge?.copyWith(fontStyle: .italic),
          ),
          Text(
            "An email was sent to you containing your tickets",
            style: text.bodyLarge,
          ),
          _link(
            "View your tickets here",
            text.titleLarge?.copyWith(decoration: .underline),
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const TicketsPage(),
              ),
            ),
          ),
          const SizedBox(height: 48),
          InkWell(
            onTap: () {
              launchUrl(Uri.parse("https://newslit.org/"));
            },
            child: Text("Donate to our cause", style: text.displayLarge),
          ),
          const SizedBox(height: 48),
          _link(
            "Click Here To Return To The Homepage.",
            text.titleLarge?.copyWith(
              fontWeight: .bold,
              fontStyle: .italic,
              decoration: .underline,
            ),
            () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
    );
  }

  Widget _link(String label, TextStyle? style, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(label, style: style),
      ),
    );
  }
}
