import 'package:flutter/material.dart';
import '../../../../domain/repositories/audit_repository.dart';

class AuditorProvider extends ChangeNotifier {
  final AuditRepository _auditRepository;

  AuditorProvider(this._auditRepository);

  Map<String, dynamic> _auditorStats = {};
  Map<String, dynamic> get auditorStats => _auditorStats;

  Map<String, dynamic> _activeCartData = {};
  Map<String, dynamic> get activeCartData => _activeCartData;

  List<dynamic> get cartItems => _activeCartData['items'] ?? [];
  String get cartStatus => _activeCartData['status'] ?? 'unknown';

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadAuditorStats() async {
    _isLoading = true;
    notifyListeners();
    try {
      final stats = await _auditRepository.getDailyStats();
      _auditorStats = stats;
    } catch (e) {
      debugPrint("Error loading auditor stats: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void listenToCart(String cartId) {
    _auditRepository.getCartStream(cartId).listen((data) {
      _activeCartData = data;
      notifyListeners();
    });
  }

  Future<void> verifyItem(String cartId, String productId) async {
    try {
      await _auditRepository.verifyItem(cartId, productId);
    } catch (e) {
      debugPrint("Error verifying item: $e");
    }
  }

  Future<void> completeAudit(String cartId) async {
    try {
      await _auditRepository.updateCartStatus(cartId, 'completed');
    } catch (e) {
      debugPrint("Error completing audit: $e");
    }
  }
}
