import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/order_confirmation.dart';
import '../../managers/checkout_manager.dart';
import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import '../router.dart';

/// Shown as soon as Stripe confirms a payment (from the checkout page, or
/// when Stripe redirects back here). Completes the order on the server,
/// which checks with Stripe that the payment succeeded, attaches the order to
/// the buyer's account and queues the confirmation email with its magic
/// link, then shows the confirmation number.
class PaymentSuccesssPage extends WatchingWidget {
  const PaymentSuccesssPage({super.key, required this.paymentIntentId});

  /// From the `payment_intent` query parameter; null if the page was opened
  /// without one.
  final String? paymentIntentId;

  @override
  Widget build(BuildContext context) {
    final id = paymentIntentId;
    callOnce((_) {
      if (id != null) di<CheckoutManager>().completeOrderCommand.run(id);
    });
    // Shown inline below; this is the local handler CommandBuilder needs.
    registerHandler(
      select: (CheckoutManager m) => m.completeOrderCommand.errors,
      handler: (context, error, _) {
        if (error != null) {
          debugPrint('Completing order failed: ${error.error}');
        }
      },
    );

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
          _confirmation(context),
          _link(
            "View your tickets here",
            text.titleLarge?.copyWith(decoration: .underline),
            () => context.go(Routes.myTickets),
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
            () => context.go(Routes.home),
          ),
        ],
      ),
    );
  }

  Widget _confirmation(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = text.titleLarge?.copyWith(fontStyle: .italic);
    final id = paymentIntentId;
    if (id == null) {
      return Text("We couldn't find your payment.", style: style);
    }
    const loading = CircularProgressIndicator();
    return CommandBuilder<String, OrderConfirmation?>(
      command: di<CheckoutManager>().completeOrderCommand,
      // The command is a shared singleton: ignore a previous visit's order.
      onData: (context, order, param) => param != id
          ? loading
          : Column(
              children: [
                Text(
                  "Confirmation number: ${order!.orderNumber}",
                  style: style,
                ),
                Text(
                  "We've emailed your confirmation to ${order.magicLinkEmail}"
                  ", with a sign-in link to view your tickets on any device.",
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
      onNullData: (context, _) => loading,
      whileRunning: (context, _, _) =>
          Text("Confirming your order...", style: style),
      onError: (context, error, _, _) => Column(
        children: [
          Text(
            error.toString().replaceFirst('Exception: ', ''),
            style: style?.copyWith(color: Colors.red),
          ),
          TextButton(
            onPressed: () => di<CheckoutManager>().completeOrderCommand.run(id),
            child: const Text("Try again"),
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
