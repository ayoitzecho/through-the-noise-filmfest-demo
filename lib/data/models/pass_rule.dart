/// Grants a pass product access to an event. Maps to `public.pass_rule`
/// (primary key: `pass_id`, `event_access`).
class PassRule {
  const PassRule({required this.passId, required this.eventAccess});

  final String passId;

  /// The `event.id` this pass grants access to.
  final String eventAccess;

  factory PassRule.fromJson(Map<String, dynamic> json) => PassRule(
    passId: json['pass_id'] as String,
    eventAccess: json['event_access'] as String,
  );

  Map<String, dynamic> toJson() => {
    'pass_id': passId,
    'event_access': eventAccess,
  };

  @override
  bool operator ==(Object other) =>
      other is PassRule &&
      other.passId == passId &&
      other.eventAccess == eventAccess;

  @override
  int get hashCode => Object.hash(passId, eventAccess);
}
