/// One line of a completed order, as copied from the cart at payment time.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.priceCents,
  });

  final String productId;
  final String name;
  final int priceCents;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['product_id'] as String,
    name: json['name'] as String? ?? '',
    priceCents: (json['price_cents'] as num?)?.toInt() ?? 0,
  );
}

/// A completed order the signed-in user owns (an `order` row).
class PlacedOrder {
  const PlacedOrder({
    required this.orderNumber,
    required this.email,
    required this.items,
  });

  /// The confirmation number shown to the customer.
  final int orderNumber;

  /// The email the confirmation (and its sign-in link) went to.
  final String email;
  final List<OrderItem> items;

  factory PlacedOrder.fromJson(Map<String, dynamic> json) => PlacedOrder(
    orderNumber: (json['order_number'] as num).toInt(),
    email: (json['email'] as String?) ?? (json['magic_link_email'] as String),
    items: [
      for (final item in (json['items'] as List?) ?? const [])
        if (item is Map<String, dynamic> && item['product_id'] is String)
          OrderItem.fromJson(item),
    ],
  );
}
