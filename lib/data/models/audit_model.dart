import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/audit_entity.dart';

class AuditModel extends AuditEntity {
  AuditModel({
    required super.id,
    required super.auditorId,
    required super.cartId,
    required super.timestamp,
    required super.discrepanciesCount,
    required super.status,
  });

  factory AuditModel.fromMap(Map<String, dynamic> map, String id) {
    return AuditModel(
      id: id,
      auditorId: map['auditorId'] ?? '',
      cartId: map['cartId'] ?? '',
      timestamp: (map['date'] as Timestamp).toDate(),
      discrepanciesCount: map['discrepanciesCount'] ?? 0,
      status: map['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'auditorId': auditorId,
      'cartId': cartId,
      'date': Timestamp.fromDate(timestamp),
      'discrepanciesCount': discrepanciesCount,
      'status': status,
    };
  }
}
