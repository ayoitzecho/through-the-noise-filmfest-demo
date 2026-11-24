/// What a product is sold as. Every product belongs to a pass or a seat
/// type (the price of one seat); see the `pass` and `seat_type` tables.
enum ProductKind { pass, seat, other }

class Product {
  final String id;
  final String name;
  final int priceCents;
  final ProductKind kind;

  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    this.kind = ProductKind.other,
  });

  /// Price formatted for display, e.g. "$15.00".
  String get priceLabel => formatCents(priceCents);

  /// Reads a `product` row. To learn its [kind], select it with the reverse
  /// relations embedded: `product(id, name, price_cents, pass(id), seat_type(id))`.
  factory Product.fromJson(Map<String, dynamic> json) {
    bool has(String relation) => switch (json[relation]) {
      List l => l.isNotEmpty,
      Map _ => true,
      _ => false,
    };
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      priceCents: (json['price_cents'] as num).toInt(),
      kind: has('pass')
          ? ProductKind.pass
          : has('seat_type')
          ? ProductKind.seat
          : ProductKind.other,
    );
  }
}

/// Formats cents as dollars, e.g. 1500 -> "$15.00".
String formatCents(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
