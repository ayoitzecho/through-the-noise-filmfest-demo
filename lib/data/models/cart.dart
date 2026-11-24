import 'product.dart';

class CartItem {
  final String id;
  final String productId;
  final Product? product;

  const CartItem({required this.id, required this.productId, this.product});

  /// The pass/seat-type part of a product only fills in if the select embeds
  /// `product(..., pass(id), seat_type(id))`.
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    id: json['id'] as String,
    productId: json['product_id'] as String,
    product: json['product'] == null
        ? null
        : Product.fromJson(json['product'] as Map<String, dynamic>),
  );
}

class Cart {
  /// Null for [none]: the user has no cart row yet.
  final String? id;
  final List<CartItem> items;

  const Cart({required this.id, required this.items});

  static const none = Cart(id: null, items: []);

  int get totalCents =>
      items.fold(0, (sum, item) => sum + (item.product?.priceCents ?? 0));

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    id: json['id'] as String,
    items: ((json['cart_item'] as List?) ?? const [])
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
