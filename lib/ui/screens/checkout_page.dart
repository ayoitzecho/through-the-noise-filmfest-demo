import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../components/bottom_bar.dart';
import '../components/ticket_button.dart';
import '../components/title_bar.dart';
import '../router.dart';

class CheckoutPage extends StatefulWidget {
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

  // Payment
  final _cardNumber = TextEditingController();
  final _expiration = TextEditingController();
  final _securityCode = TextEditingController();
  final _nameOnCard = TextEditingController();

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
    _cardNumber,
    _expiration,
    _securityCode,
    _nameOnCard,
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
                _billingSection(context),
                const SizedBox(height: 48),
                _paymentSection(context),
                const SizedBox(height: 48),
                // TODO(backend): once payCommand exists, switch to
                // TicketButton(command: ..., runningLabel: 'Paying...').
                Center(
                  child: TicketButton.tap(
                    label: "Purchase tickets",
                    onTap: _submit,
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

  Widget _billingSection(BuildContext context) {
    return _section(context, "Billing Address", [
      _field(
        _country,
        "Country",
        autofillHints: const [AutofillHints.countryName],
      ),
      _row([
        _field(
          _firstName,
          "First Name",
          autofillHints: const [AutofillHints.givenName],
        ),
        _field(
          _lastName,
          "Last Name",
          autofillHints: const [AutofillHints.familyName],
        ),
      ]),
      _field(
        _address,
        "Address",
        autofillHints: const [AutofillHints.streetAddressLine1],
      ),
      _field(
        _unit,
        "Apt, suite, bldg, etc. (optional)",
        autofillHints: const [AutofillHints.streetAddressLine2],
        required: false,
      ),
      _row([
        _field(_city, "City", autofillHints: const [AutofillHints.addressCity]),
        _field(
          _state,
          "State",
          autofillHints: const [AutofillHints.addressState],
        ),
        _field(
          _zip,
          "ZIP Code",
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.postalCode],
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9\-]')),
            LengthLimitingTextInputFormatter(10),
          ],
          validator: _validateZip,
        ),
      ]),
    ]);
  }

  Widget _paymentSection(BuildContext context) {
    return _section(context, "Payment", [
      _field(
        _cardNumber,
        "Card Number",
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.creditCardNumber],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(19),
          _CardNumberFormatter(),
        ],
        validator: _validateCardNumber,
      ),
      _row([
        _field(
          _expiration,
          "Expiration Date (MM/YY)",
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.creditCardExpirationDate],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
            _ExpirationFormatter(),
          ],
          validator: _validateExpiration,
        ),
        _field(
          _securityCode,
          "Security Code",
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.creditCardSecurityCode],
          obscureText: true,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          validator: _validateSecurityCode,
        ),
      ]),
      _field(
        _nameOnCard,
        "Name on Card",
        autofillHints: const [AutofillHints.creditCardName],
        textInputAction: TextInputAction.done,
      ),
    ]);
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

  Widget _row(List<Widget> children) {
    return Row(
      crossAxisAlignment: .start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(child: children[i]),
        ],
      ],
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

  static String? _validateZip(String? value) {
    final ok = RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value!);
    return ok ? null : "Enter a valid ZIP code";
  }

  static String? _validateCardNumber(String? value) {
    final digits = value!.replaceAll(' ', '');
    if (digits.length < 13 || !_luhn(digits)) {
      return "Enter a valid card number";
    }
    return null;
  }

  static String? _validateExpiration(String? value) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value!);
    if (match == null) return "Use MM/YY";
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return "Invalid month";
    final now = DateTime.now();
    // Card is valid through the last day of its expiration month.
    if (DateTime(year, month + 1).isBefore(DateTime(now.year, now.month + 1))) {
      return "Card has expired";
    }
    return null;
  }

  static String? _validateSecurityCode(String? value) {
    return value!.length >= 3 ? null : "Enter a valid security code";
  }

  static bool _luhn(String digits) {
    var sum = 0;
    var doubleIt = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var d = int.parse(digits[i]);
      if (doubleIt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0;
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // TODO(backend): hand these off to a CheckoutManager command, e.g.
    //   di<CheckoutManager>().payCommand.run(details);
    // ignore: unused_local_variable
    final details = (
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      country: _country.text.trim(),
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      address: _address.text.trim(),
      unit: _unit.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      zip: _zip.text.trim(),
      cardNumber: _cardNumber.text.replaceAll(' ', ''),
      expiration: _expiration.text,
      securityCode: _securityCode.text,
      nameOnCard: _nameOnCard.text.trim(),
    );

    context.go(Routes.paymentSuccess);
  }
}

/// Groups card digits as `1234 5678 9012 3456`.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Inserts the slash in `MM/YY` as the user types.
class _ExpirationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text;
    final text = digits.length > 2
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
