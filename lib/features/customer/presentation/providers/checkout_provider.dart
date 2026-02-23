import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:smart_sauda1/data/models/order_model.dart';
import 'package:smart_sauda1/domain/entities/order_entity.dart';
import 'package:smart_sauda1/domain/repositories/order_repository.dart';
import 'package:smart_sauda1/domain/repositories/product_repository.dart';
import 'package:smart_sauda1/domain/usecases/process_payment_usecase.dart';

class CheckoutProvider extends ChangeNotifier {
  final ProcessPaymentUseCase _processPaymentUseCase;
  final OrderRepository _orderRepository;
  final ProductRepository _productRepository;

  CheckoutProvider(this._processPaymentUseCase, this._orderRepository, this._productRepository);

  String? _activeCartId;
  String? get activeCartId => _activeCartId;

  Future<void> startNewCartSession(String userId) async {
    debugPrint("DEBUG: startNewCartSession triggered for user: $userId");
    final cartId = 'CART_${DateTime.now().millisecondsSinceEpoch}';
    
    // Fetch all products from DB to auto-populate the cart
    List<Map<String, dynamic>> initialItems = [];
    try {
      debugPrint("DEBUG: Fetching products from repository...");
      final products = await _productRepository.getProducts();
      debugPrint("DEBUG: Repository returned ${products.length} products.");
      
      initialItems = products.map((p) => {
        'id': p.id,
        'name': p.name,
        'price': p.price,
        'category': p.category,
        'isVerified': false,
        'addedAt': DateTime.now().toIso8601String(),
      }).toList();
      debugPrint("DEBUG: Prepared ${initialItems.length} initial items for cart.");
    } catch (e) {
      debugPrint("DEBUG ERROR: Failed to fetch initial products: $e");
    }

    debugPrint("DEBUG: Calling repository to create cart session: $cartId");
    await _orderRepository.createCartSession(cartId, userId, initialItems: initialItems);
    _activeCartId = cartId;
    debugPrint("DEBUG: Active Cart ID set to: $_activeCartId");
    notifyListeners();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String? _scannedProductName;
  String? get scannedProductName => _scannedProductName;

  Future<void> scanAndAddProduct(String barcode) async {
    _error = null;
    _scannedProductName = null;
    _isLoading = true;
    notifyListeners();

    try {
      final product = await _productRepository.getProductByBarcode(barcode);
      if (product != null) {
        _scannedProductName = product.name;
        await addProductToCart({
          'id': product.id,
          'name': product.name,
          'price': product.price,
          'category': product.category,
        });
      } else {
        // Fallback for testing: Use mock data if product not found
        debugPrint("DEBUG: Product $barcode not found. Using MOCK data for testing.");
        _scannedProductName = "Mock Product ($barcode)";
        await addProductToCart({
          'id': 'MOCK_$barcode',
          'name': _scannedProductName!,
          'price': 250.0,
          'category': 'Testing',
        });
        _error = "Note: Using Mock data (Barcode $barcode not in DB)";
        notifyListeners();
      }
    } catch (e) {
      _error = "Search Failed: $e";
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProductToCart(Map<String, dynamic> productData) async {
    _error = null;
    debugPrint("DEBUG: addProductToCart called for ID: $_activeCartId");
    
    if (_activeCartId != null) {
      try {
        final item = {
          ...productData,
          'isVerified': false,
          'addedAt': DateTime.now().toIso8601String(),
        };
        
        debugPrint("DEBUG: Sending item to repository: ${item['name']}");
        await _orderRepository.addItemToCart(_activeCartId!, item);
        
        _error = null;
        debugPrint("DEBUG: Repository call finished successfully for: $_activeCartId");
        notifyListeners();
      } catch (e) {
        _error = "Firestore Update Failed: $e";
        debugPrint("DEBUG ERROR: $_error");
        notifyListeners();
      }
    } else {
      _error = "Error: No active cart ID found in provider.";
      debugPrint("DEBUG ERROR: $_error");
      notifyListeners();
    }
  }

  Stream<Map<String, dynamic>> get cartStream {
    if (_activeCartId != null) {
      return _orderRepository.getCartStream(_activeCartId!);
    }
    return Stream.value({});
  }

  Future<bool> processPayment({
    required String userId,
    required double totalAmount,
    required List<OrderItemEntity> items,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newOrder = OrderModel(
        id: const Uuid().v4(),
        userId: userId,
        totalAmount: totalAmount,
        timestamp: DateTime.now(),
        status: 'completed',
        items: items,
      );

      await _processPaymentUseCase.execute(newOrder);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
