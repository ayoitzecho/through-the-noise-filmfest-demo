/// A completed order, as returned by the `complete-order` Edge Function.
class OrderConfirmation {
  const OrderConfirmation({
    required this.orderNumber,
    required this.subtotalCents,
    required this.taxCents,
    required this.totalCents,
    required this.email,
    required this.magicLinkEmail,
    required this.createdAt,
  });

  /// The confirmation number shown to the customer: an integer that counts
  /// up from 1001 in the order payments succeeded.
  final int orderNumber;
  final int subtotalCents;
  final int taxCents;
  final int totalCents;
  final String? email;

  /// The email the magic link (in the confirmation email) was sent to. It
  /// signs in to the account that owns this order and its tickets.
  final String magicLinkEmail;
  final DateTime createdAt;

  factory OrderConfirmation.fromJson(Map<String, dynamic> json) =>
      OrderConfirmation(
        orderNumber: (json['orderNumber'] as num).toInt(),
        subtotalCents: (json['subtotalCents'] as num).toInt(),
        taxCents: (json['taxCents'] as num).toInt(),
        totalCents: (json['totalCents'] as num).toInt(),
        email: json['email'] as String?,
        magicLinkEmail: json['magicLinkEmail'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
