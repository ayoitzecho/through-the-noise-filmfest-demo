import 'package:flutter/material.dart';
import 'package:flutter_stripe_web/flutter_stripe_web.dart';

/// Stripe's Payment Element: the card form, rendered by Stripe in an
/// iframe. Card numbers never touch this app.
Widget buildStripePaymentForm({required String clientSecret}) {
  return PaymentElement(
    clientSecret: clientSecret,
    onCardChanged: (_) {},
    layout: PaymentElementLayout.tabs,
    appearance: const ElementAppearance(theme: ElementTheme.night),
  );
}

/// Confirms the PaymentIntent with whatever the user entered in the Payment
/// Element. Cards finish in place; a redirect-based method (if you enable
/// one in the Stripe dashboard) returns to [returnUrl].
Future<void> confirmStripePayment({
  required String clientSecret,
  required String returnUrl,
  required String merchantName,
}) async {
  final PaymentIntent intent;
  try {
    intent = await WebStripe.instance.confirmPaymentElement(
      ConfirmPaymentElementOptions(
        confirmParams: ConfirmPaymentParams(return_url: returnUrl),
        redirect: PaymentConfirmationRedirect.ifRequired,
      ),
    );
  } catch (e) {
    // Stripe.js rejects with a StripeError (e.g. "Your card was declined.")
    // whose message is written for customers. It comes from stripe_js,
    // which this app doesn't depend on directly, so read it dynamically.
    String? message;
    try {
      message = (e as dynamic).message as String?;
    } catch (_) {}
    throw Exception(message ?? 'Payment failed. Please try again.');
  }
  if (intent.status != PaymentIntentsStatus.Succeeded &&
      intent.status != PaymentIntentsStatus.Processing) {
    throw Exception('Payment was not completed (${intent.status.name}).');
  }
}
