class AuditEntity {
  final String id;
  final String auditorId;
  final String cartId;
  final DateTime timestamp;
  final int discrepanciesCount;
  final String status; // e.g., 'verified', 'flagged'

  AuditEntity({
    required this.id,
    required this.auditorId,
    required this.cartId,
    required this.timestamp,
    required this.discrepanciesCount,
    required this.status,
  });
}
