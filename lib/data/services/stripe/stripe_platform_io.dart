import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// On mobile the card form is Stripe's PaymentSheet, which opens when the
/// user taps Purchase, so there's nothing to embed in the page.
Widget buildStripePaymentForm({required String clientSecret}) {
  return const Text('You will enter your card details in the next step.');
}

/// Shows the PaymentSheet for the PaymentIntent and waits for the result.
/// Throws an [Exception] with a message to show if the user cancels or
/// the payment fails.
Future<void> confirmStripePayment({
  required String clientSecret,
  required String returnUrl,
  required String merchantName,
}) async {
  try {
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: merchantName,
      ),
    );
    await Stripe.instance.presentPaymentSheet();
  } on StripeException catch (e) {
    if (e.error.code == FailureCode.Canceled) {
      throw Exception('Payment cancelled.');
    }
    throw Exception(e.error.localizedMessage ?? 'Payment failed.');
  }
}
