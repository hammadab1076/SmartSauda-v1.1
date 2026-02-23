import '../../domain/entities/audit_entity.dart';
import '../../domain/repositories/audit_repository.dart';
import '../datasources/firestore_datasource.dart';

class AuditRepositoryImpl implements AuditRepository {
  final FirestoreDataSource _dataSource;

  AuditRepositoryImpl(this._dataSource);

  @override
  Future<List<AuditEntity>> getAudits(String auditorId) async {
    return await _dataSource.getAudits(auditorId);
  }

  @override
  Future<Map<String, dynamic>> getDailyStats() async {
    final audits = await _dataSource.getAllAudits();
    final today = DateTime.now();
    final todayAudits = audits.where((audit) {
      return audit.timestamp.year == today.year &&
             audit.timestamp.month == today.month &&
             audit.timestamp.day == today.day;
    }).toList();

    return {
      'todaysAudits': todayAudits.length,
      'discrepancies': audits.fold(0, (total, audit) => total + audit.discrepanciesCount),
    };
  }

  @override
  Stream<Map<String, dynamic>> getCartStream(String cartId) {
    return _dataSource.getCartStream(cartId).map((doc) => doc.data() ?? {});
  }

  @override
  Future<void> verifyItem(String cartId, String productId) async {
    await _dataSource.verifyItemInCart(cartId, productId);
  }

  @override
  Future<void> updateCartStatus(String cartId, String status) async {
    await _dataSource.updateCartStatus(cartId, status);
  }
}
