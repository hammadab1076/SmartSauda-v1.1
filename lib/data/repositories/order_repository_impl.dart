import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../datasources/firestore_datasource.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirestoreDataSource _dataSource;

  OrderRepositoryImpl(this._dataSource);

  @override
  Future<List<OrderEntity>> getOrders(String userId) async {
    return await _dataSource.getOrders(userId);
  }

  @override
  Future<List<OrderEntity>> getAllOrders() async {
    return await _dataSource.getAllOrders();
  }

  @override
  Future<Map<String, dynamic>> getDailyStats() async {
    final orders = await _dataSource.getAllOrders();
    final today = DateTime.now();
    final todayOrders = orders.where((order) {
      return order.timestamp.year == today.year &&
             order.timestamp.month == today.month &&
             order.timestamp.day == today.day;
    }).toList();

    double todaySales = todayOrders.fold(0.0, (total, order) => total + order.totalAmount);

    return {
      'todaysSales': todaySales,
      'todaysOrders': todayOrders.length,
      'totalOrders': orders.length,
      // Note: 'totalInvoices' and 'activeUsers' would typically require more complex queries or separate collections
      // For now, we'll derive what we can or mock the complex parts if datasource doesn't support them yet
      'totalInvoices': orders.length, // Assuming 1 invoice per order
    };
  }
  @override
  Future<void> createOrder(OrderEntity order) async {
    if (order is! OrderModel) {
       throw Exception("OrderEntity must be OrderModel for now"); 
    }
    await _dataSource.createOrder(order);
  }

  @override
  Future<void> createCartSession(String cartId, String userId, {List<Map<String, dynamic>> initialItems = const []}) async {
    await _dataSource.createCartSession(cartId, userId, initialItems: initialItems);
  }

  @override
  Future<int> getUserCount() async {
    return await _dataSource.getUserCount();
  }

  @override
  Stream<Map<String, dynamic>> getCartStream(String cartId) {
    return _dataSource.getCartStream(cartId).map((doc) => doc.data() ?? {});
  }

  @override
  Future<void> addItemToCart(String cartId, Map<String, dynamic> item) async {
    await _dataSource.addItemToCart(cartId, item);
  }

  @override
  Stream<List<UserEntity>> getUsersStream() {
    return _dataSource.getUsersStream();
  }

  @override
  Future<void> updateUserStatus(String userId, bool isActive) async {
    await _dataSource.updateUserStatus(userId, isActive);
  }
}
