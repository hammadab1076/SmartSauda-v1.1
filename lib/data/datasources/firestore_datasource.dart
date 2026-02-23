import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/audit_model.dart';
import '../../features/auth/data/models/user_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Products ---
  Future<List<ProductModel>> getProducts() async {
    debugPrint("DEBUG FS: Fetching from 'productA' and 'productB'...");
    
    final results = await Future.wait([
      _firestore.collection('productA').get(),
      _firestore.collection('productB').get(),
    ]);

    final List<ProductModel> allProducts = [];
    
    for (var snapshot in results) {
      allProducts.addAll(
        snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList()
      );
    }
    
    debugPrint("DEBUG FS: Found ${allProducts.length} total products.");
    return allProducts;
  }

  Future<ProductModel?> getProductByBarcode(String barcode) async {
    debugPrint("DEBUG FS: Searching for barcode: $barcode in productA and productB");
    
    // Check productA
    final snapshotA = await _firestore.collection('productA').where('barcode', isEqualTo: barcode).limit(1).get();
    if (snapshotA.docs.isNotEmpty) {
      return ProductModel.fromMap(snapshotA.docs.first.data(), snapshotA.docs.first.id);
    }

    // Check productB
    final snapshotB = await _firestore.collection('productB').where('barcode', isEqualTo: barcode).limit(1).get();
    if (snapshotB.docs.isNotEmpty) {
      return ProductModel.fromMap(snapshotB.docs.first.data(), snapshotB.docs.first.id);
    }

    return null;
  }

  // --- Orders ---
  Future<List<OrderModel>> getOrders(String userId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<OrderModel>> getAllOrders() async {
    final snapshot = await _firestore.collection('orders').orderBy('date', descending: true).get();
    return snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
  }

  // --- Audits ---
  Future<List<AuditModel>> getAudits(String auditorId) async {
    final snapshot = await _firestore
        .collection('audits')
        .where('auditorId', isEqualTo: auditorId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) => AuditModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<AuditModel>> getAllAudits() async {
    final snapshot = await _firestore.collection('audits').orderBy('date', descending: true).get();
    return snapshot.docs.map((doc) => AuditModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<void> createOrder(OrderModel order) async {
    await _firestore.collection('orders').doc(order.id).set(order.toMap());
  }

  // --- Cart Sessions ---
  Future<void> createCartSession(String cartId, String userId, {List<Map<String, dynamic>> initialItems = const []}) async {
    final docRef = _firestore.collection('carts').doc(cartId);
    
    // First, set the document with basic root fields
    debugPrint("DEBUG FS: Creating cart $cartId for user $userId with ${initialItems.length} initial items");
    await docRef.set({
      'id': cartId,
      'userId': userId,
      'status': 'active',
      'timestamp': FieldValue.serverTimestamp(),
      'items': initialItems, // Start with the provided items from DB
    });
    debugPrint("DEBUG FS: Cart $cartId created successfully in Firestore.");
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getCartStream(String cartId) {
    return _firestore.collection('carts').doc(cartId).snapshots();
  }

  Future<void> addItemToCart(String cartId, Map<String, dynamic> item) async {
    // Reverting to the logic that was proven to work in the diagnostic test
    await _firestore.collection('carts').doc(cartId).update({
      'items': FieldValue.arrayUnion([item]),
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCartStatus(String cartId, String status) async {
    await _firestore.collection('carts').doc(cartId).update({
      'status': status,
    });
  }

  Future<void> verifyItemInCart(String cartId, String productId) async {
    // This requires fetching the cart first or using a cloud function/complex update
    // For simplicity, we'll fetch and update locally for now
    final doc = await _firestore.collection('carts').doc(cartId).get();
    if (!doc.exists) return;
    
    final List<dynamic> items = List.from(doc.data()?['items'] ?? []);
    final index = items.indexWhere((item) => item['id'] == productId);
    
    if (index != -1) {
      items[index]['isVerified'] = true;
      await _firestore.collection('carts').doc(cartId).update({'items': items});
    }
  }

  Future<int> getUserCount() async {
    final snapshot = await _firestore.collection('users').count().get();
    return snapshot.count ?? 0;
  }

  Stream<List<UserModel>> getUsersStream() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> updateUserStatus(String userId, bool isActive) async {
    await _firestore.collection('users').doc(userId).update({
      'isActive': isActive,
    });
  }
}
