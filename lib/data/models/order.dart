/// Values allowed by the `order.status` check constraint.
enum OrderStatus {
  pending,
  paid,
  expired,
  cancelled;

  static OrderStatus fromJson(String value) => OrderStatus.values.byName(value);

  String toJson() => name;
}

/// A user's purchase of tickets and/or passes. Maps to `public.order`.
class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.isPaid,
    required this.createdAt,
    required this.totalCents,
    required this.status,
    this.expiresAt,
    this.paidAt,
  });

  final String id;
  final String userId;
  final bool isPaid;
  final DateTime createdAt;
  final int totalCents;
  final OrderStatus status;
  final DateTime? expiresAt;
  final DateTime? paidAt;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    isPaid: json['is_paid'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
    totalCents: json['total_cents'] as int,
    status: OrderStatus.fromJson(json['status'] as String),
    expiresAt: json['expires_at'] == null
        ? null
        : DateTime.parse(json['expires_at'] as String),
    paidAt: json['paid_at'] == null
        ? null
        : DateTime.parse(json['paid_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'is_paid': isPaid,
    'created_at': createdAt.toUtc().toIso8601String(),
    'total_cents': totalCents,
    'status': status.toJson(),
    'expires_at': expiresAt?.toUtc().toIso8601String(),
    'paid_at': paidAt?.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is Order &&
      other.id == id &&
      other.userId == userId &&
      other.isPaid == isPaid &&
      other.createdAt == createdAt &&
      other.totalCents == totalCents &&
      other.status == status &&
      other.expiresAt == expiresAt &&
      other.paidAt == paidAt;

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    isPaid,
    createdAt,
    totalCents,
    status,
    expiresAt,
    paidAt,
  );
}
