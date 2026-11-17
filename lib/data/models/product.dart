class Product {
  final String id;
  final String name;
  final int priceCents;

  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
  });

  /// Price formatted for display, e.g. "$15.00".
  String get priceLabel => '\$${(priceCents / 100).toStringAsFixed(2)}';

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    priceCents: (json['price_cents'] as num).toInt(),
  );
}
