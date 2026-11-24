/// A completed order, as returned by the `complete-order` Edge Function.
class OrderConfirmation {
  const OrderConfirmation({
    required this.orderNumber,
    required this.subtotalCents,
    required this.taxCents,
    required this.totalCents,
    required this.email,
    required this.createdAt,
  });

  /// Counts up from 1001 in the order payments succeeded.
  final int orderNumber;
  final int subtotalCents;
  final int taxCents;
  final int totalCents;
  final String? email;
  final DateTime createdAt;

  /// What the customer sees and quotes, e.g. `TTN-1001`.
  String get confirmationNumber => 'TTN-$orderNumber';

  factory OrderConfirmation.fromJson(Map<String, dynamic> json) =>
      OrderConfirmation(
        orderNumber: (json['orderNumber'] as num).toInt(),
        subtotalCents: (json['subtotalCents'] as num).toInt(),
        taxCents: (json['taxCents'] as num).toInt(),
        totalCents: (json['totalCents'] as num).toInt(),
        email: json['email'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
