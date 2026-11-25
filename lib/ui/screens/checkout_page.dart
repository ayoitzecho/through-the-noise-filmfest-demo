import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/services/stripe/stripe_service.dart';
import '../../managers/checkout_manager.dart';
import '../components/bottom_bar.dart';
import '../components/ticket_button.dart';
import '../components/title_bar.dart';
import '../router.dart';

/// Contact and billing details are our own form; the card is entered in
/// Stripe's own UI (Payment Element on web, PaymentSheet on mobile), so
/// card numbers never pass through this app.
class CheckoutPage extends WatchingStatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  // Contact
  final _email = TextEditingController();
  final _phone = TextEditingController();

  // Billing address
  final _country = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _address = TextEditingController();
  final _unit = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _zip = TextEditingController();

  List<TextEditingController> get _controllers => [
    _email,
    _phone,
    _country,
    _firstName,
    _lastName,
    _address,
    _unit,
    _city,
    _state,
    _zip,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A fresh PaymentIntent on every visit: the cart may have changed.
    callOnce((_) => di<CheckoutManager>().startCheckoutCommand.run());

    registerHandler(
      select: (CheckoutManager m) => m.startCheckoutCommand.errors,
      handler: (context, error, _) {
        if (error == null) return;
        _showError(context, error.error);
      },
    );
    // TicketButton shows the pay error under the button; this listener is
    // the local handler its CommandBuilder requires.
    registerHandler(
      select: (CheckoutManager m) => m.payCommand.errors,
      handler: (context, error, _) {
        if (error != null) debugPrint('Payment failed: ${error.error}');
      },
    );
    // Stripe accepted the payment.
    // Stripe accepted the payment: the success page records the order and
    // shows its confirmation number.
    registerHandler(
      select: (CheckoutManager m) => m.payCommand,
      handler: (context, paymentIntentId, _) {
        if (paymentIntentId != null) {
          context.go(Routes.paymentSuccessFor(paymentIntentId));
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(64.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text("Checkout", style: theme.textTheme.displayLarge),
                _contactSection(context),
                const SizedBox(height: 48),
                _paymentSection(context),
                const SizedBox(height: 48),
                Center(
                  child: TicketButton(
                    command: di<CheckoutManager>().payCommand,
                    // Read at tap time: the text fields change without
                    // rebuilding this page, so a build-time param would send
                    // stale (often empty) details, and the server needs the
                    // email for the order's magic link.
                    paramBuilder: () => (
                      customer: _customer(),
                      returnUrl: Uri.base
                          .resolve(Routes.paymentSuccess)
                          .toString(),
                    ),
                    beforeRun: _validate,
                    label: "Purchase tickets",
                    runningLabel: "Loading...",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sections
  // ---------------------------------------------------------------------------

  Widget _contactSection(BuildContext context) {
    return _section(context, "Contact", [
      _field(
        _email,
        "Email",
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        validator: _validateEmail,
      ),
      _field(
        _phone,
        "Phone Number",
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]')),
        ],
        validator: _validatePhone,
      ),
    ]);
  }

  Widget _paymentSection(BuildContext context) {
    final theme = Theme.of(context);
    final command = di<CheckoutManager>().startCheckoutCommand;
    const loading = Center(child: CircularProgressIndicator());

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text("Payment", style: theme.textTheme.headlineLarge),
        const SizedBox(height: 16),
        CommandBuilder<void, PaymentIntentInfo?>(
          command: command,
          onData: (context, intent, _) => Column(
            crossAxisAlignment: .stretch,
            children: [
              Text(
                "Total: \$${(intent!.amountCents / 100).toStringAsFixed(2)}",
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              // Keyed on the client secret: a new PaymentIntent needs a
              // new form.
              KeyedSubtree(
                key: ValueKey(intent.clientSecret),
                child: di<StripeService>().paymentForm(intent.clientSecret),
              ),
            ],
          ),
          // Before the first run finishes there's no intent yet.
          onNullData: (context, _) => loading,
          whileRunning: (context, _, _) => loading,
          // The snackbar comes from the errors handler in build(), which is
          // also the local handler CommandBuilder asserts on.
          onError: (context, _, _, _) => Center(
            child: TextButton(
              onPressed: command.run,
              child: const Text("Couldn't load payment. Try again"),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Building blocks
  // ---------------------------------------------------------------------------

  Widget _section(BuildContext context, String title, List<Widget> fields) {
    final theme = Theme.of(context);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(title, style: theme.textTheme.headlineLarge),
          const SizedBox(height: 16),
          for (final field in fields)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: field),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
    FormFieldValidator<String>? validator,
    bool required = true,
    bool obscureText = false,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return required ? "$label is required" : null;
        return validator?.call(text);
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  static String? _validateEmail(String? value) {
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!);
    return ok ? null : "Enter a valid email address";
  }

  static String? _validatePhone(String? value) {
    final digits = value!.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 ? null : "Enter a valid phone number";
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------

  /// Runs before [CheckoutManager.payCommand]; a false return stops it.
  bool _validate() => _formKey.currentState?.validate() ?? false;

  CustomerDetails _customer() {
    String join(List<String> parts) =>
        parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(', ');
    return (
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      name: '${_firstName.text.trim()} ${_lastName.text.trim()}'.trim(),
      address: join([
        _address.text,
        _unit.text,
        _city.text,
        '${_state.text.trim()} ${_zip.text.trim()}',
        _country.text,
      ]),
    );
  }

  void _showError(BuildContext context, Object? error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
