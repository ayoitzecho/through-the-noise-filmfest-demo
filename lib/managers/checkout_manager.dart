import 'package:flutter_it/flutter_it.dart';

import '../data/models/order_confirmation.dart';
import '../data/services/stripe/stripe_service.dart';
import 'auth_manager.dart';

/// Paying for the cart with Stripe.
///
/// 1. [startCheckoutCommand] (on page open) creates a PaymentIntent for the
///    cart, so the Stripe card form has a client secret to render with.
/// 2. [payCommand] (the Purchase button) re-prices the intent, attaches the
///    customer's details, and confirms the payment with Stripe.
class CheckoutManager {
  CheckoutManager({StripeService? stripe, AuthManager? auth})
    : _stripe = stripe ?? di<StripeService>(),
      _auth = auth ?? di<AuthManager>();

  final StripeService _stripe;
  final AuthManager _auth;

  /// Its result is the cart's PaymentIntent: null until the first run
  /// completes. The page renders it with a `CommandBuilder`.
  late final startCheckoutCommand =
      Command.createAsyncNoParam<PaymentIntentInfo?>(() async {
        await _auth.ensureSignedIn();
        return _stripe.createPaymentIntent();
      }, initialValue: null);

  /// Takes the customer's details and the URL Stripe returns to if the
  /// payment method needs a redirect. Returns the PaymentIntent ID once
  /// Stripe has accepted the payment; throws (into `errors`) if it's
  /// declined or cancelled.
  late final payCommand =
      Command.createAsync<
        ({CustomerDetails customer, String returnUrl}),
        String?
      >((p) async {
        final intent = startCheckoutCommand.value;
        if (intent == null) throw Exception('Payment is still loading.');

        // Same intent and client secret; only the amount and details change.
        final updated = await _stripe.updatePaymentIntent(
          intent.id,
          p.customer,
        );
        await _stripe.confirmPayment(
          updated.clientSecret,
          returnUrl: p.returnUrl,
        );
        return updated.id;
      }, initialValue: null);

  /// Param: the PaymentIntent ID. Result: the order, with its confirmation
  /// number. Runs on the success page as soon as the payment is confirmed.
  late final completeOrderCommand =
      Command.createAsync<String, OrderConfirmation?>(
        (paymentIntentId) => _stripe.completeOrder(paymentIntentId),
        initialValue: null,
      );

  void dispose() {
    startCheckoutCommand.dispose();
    payCommand.dispose();
    completeOrderCommand.dispose();
  }
}
