import 'package:flutter/widgets.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/order_confirmation.dart';
import 'stripe_platform.dart';

/// A PaymentIntent as the app needs it. Only the client secret ever comes
/// to the app; the Stripe secret key stays in the Edge Function.
class PaymentIntentInfo {
  const PaymentIntentInfo({
    required this.id,
    required this.clientSecret,
    required this.amountCents,
  });

  final String id;
  final String clientSecret;
  final int amountCents;

  factory PaymentIntentInfo.fromJson(Map<String, dynamic> json) =>
      PaymentIntentInfo(
        id: json['paymentIntentId'] as String,
        clientSecret: json['clientSecret'] as String,
        amountCents: json['amountCents'] as int,
      );
}

/// Contact and billing details from the checkout form, sent to Stripe as
/// the receipt email and PaymentIntent metadata.
typedef CustomerDetails = ({
  String email,
  String phone,
  String name,
  String address,
});

/// Wraps Stripe: the `create-payment-intent` Edge Function and the
/// flutter_stripe SDK. Holds no app state.
class StripeService {
  StripeService({FunctionsClient? functions})
    : _functions = functions ?? di<FunctionsClient>();

  final FunctionsClient _functions;

  static const _function = 'create-payment-intent';
  static const merchantName = 'Through The Noise';

  /// Loads Stripe with the publishable key. Call once before [runApp].
  static Future<void> initialise(String publishableKey) async {
    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
  }

  /// Creates a PaymentIntent for the signed-in user's cart. The Edge
  /// Function prices the cart itself, so no amount is sent from here.
  Future<PaymentIntentInfo> createPaymentIntent() => _invoke(const {});

  /// Re-prices [paymentIntentId] (the cart may have changed) and attaches
  /// the customer's details before paying.
  Future<PaymentIntentInfo> updatePaymentIntent(
    String paymentIntentId,
    CustomerDetails customer,
  ) => _invoke({
    'paymentIntentId': paymentIntentId,
    'email': customer.email,
    'phone': customer.phone,
    'name': customer.name,
    'address': customer.address,
  });

  Future<PaymentIntentInfo> _invoke(Map<String, dynamic> body) async =>
      PaymentIntentInfo.fromJson(await _call(_function, body));

  /// Records the order for a payment Stripe says succeeded and returns its
  /// confirmation number. The server also attaches the order to the buyer's
  /// account and queues the confirmation email with its magic link. Safe to
  /// call again for the same payment.
  ///
  /// Works in a Stripe sandbox. What a sandbox doesn't do is send Stripe's
  /// own receipt emails automatically (send one by hand from the Dashboard
  /// if needed). The order email comes from tools/email_worker, not Stripe.
  Future<OrderConfirmation> completeOrder(String paymentIntentId) async =>
      OrderConfirmation.fromJson(
        await _call('complete-order', {'paymentIntentId': paymentIntentId}),
      );

  Future<Map<String, dynamic>> _call(
    String function,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _functions.invoke(function, body: body);
      return response.data as Map<String, dynamic>;
    } on FunctionException catch (e) {
      // The function returns { error: "..." } with a message safe to show.
      final details = e.details;
      final message = details is Map ? details['error'] : null;
      throw Exception(message ?? 'Something went wrong with the payment.');
    }
  }

  /// The card form for this platform (embedded on web, none on mobile).
  Widget paymentForm(String clientSecret) =>
      buildStripePaymentForm(clientSecret: clientSecret);

  /// Charges the card the user entered. Throws if the payment fails or the
  /// user cancels.
  Future<void> confirmPayment(
    String clientSecret, {
    required String returnUrl,
  }) => confirmStripePayment(
    clientSecret: clientSecret,
    returnUrl: returnUrl,
    merchantName: merchantName,
  );
}
