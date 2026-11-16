/// A purchasable pass type. Maps to `public.pass_product`.
class PassProduct {
  const PassProduct({
    required this.id,
    this.name,
    required this.priceCents,
    required this.createdAt,
  });

  final String id;
  final String? name;
  final int priceCents;
  final DateTime createdAt;

  factory PassProduct.fromJson(Map<String, dynamic> json) => PassProduct(
    id: json['id'] as String,
    name: json['name'] as String?,
    priceCents: json['price_cents'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price_cents': priceCents,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is PassProduct &&
      other.id == id &&
      other.name == name &&
      other.priceCents == priceCents &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, priceCents, createdAt);
}
