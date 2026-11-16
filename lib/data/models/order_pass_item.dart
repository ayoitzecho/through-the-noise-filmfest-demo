/// A pass product purchased within an order. Maps to `public.order_pass_item`.
class OrderPassItem {
  const OrderPassItem({
    required this.id,
    required this.orderId,
    required this.passProductId,
    required this.userId,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String passProductId;
  final String userId;
  final DateTime createdAt;

  factory OrderPassItem.fromJson(Map<String, dynamic> json) => OrderPassItem(
    id: json['id'] as String,
    orderId: json['order_id'] as String,
    passProductId: json['pass_product_id'] as String,
    userId: json['user_id'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_id': orderId,
    'pass_product_id': passProductId,
    'user_id': userId,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is OrderPassItem &&
      other.id == id &&
      other.orderId == orderId &&
      other.passProductId == passProductId &&
      other.userId == userId &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, orderId, passProductId, userId, createdAt);
}
