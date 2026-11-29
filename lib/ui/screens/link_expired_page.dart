import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import '../router.dart';

/// Where the festival's support team can be reached.
const supportEmail = 'info@throughthenoise.fest';

/// Shown when the "View your tickets" link from a confirmation email can't
/// be used: it expired, was already used, or the account has no orders.
///
/// Laid out like [Error404]. The wording stays calm and specific (what
/// happened, why, what to do next) and asks for nothing sensitive, so it
/// doesn't read like a phishing page.
class LinkExpiredPage extends StatelessWidget {
  @Preview(name: "Link expired")
  const LinkExpiredPage({super.key});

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
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          spacing: 16,
          children: [
            Text("Link Expired", style: theme.textTheme.displayLarge),
            Text(
              "This ticket link is no longer valid",
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge,
            ),
            Text(
              "For your security, the link in your order confirmation email "
              "can only be used once and expires after a short time.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            Text(
              "Need help accessing your tickets? Email our support team at "
              "the address below and include your confirmation number.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            TextButton(
              onPressed: () => launchUrl(Uri.parse('mailto:$supportEmail')),
              child: Text(supportEmail, style: theme.textTheme.titleLarge),
            ),
            ElevatedButton(
              onPressed: () => context.go(Routes.home),
              child: const Text("Go to homepage"),
            ),
          ],
        ),
      ),
    );
  }
}
