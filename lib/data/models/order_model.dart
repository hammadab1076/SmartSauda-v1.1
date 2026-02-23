import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  OrderModel({
    required super.id,
    required super.userId,
    required super.totalAmount,
    required super.timestamp,
    required super.status,
    required super.items,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    var itemsList = <OrderItemEntity>[];
    if (map['items'] != null) {
      itemsList = (map['items'] as List).map((i) {
        return OrderItemEntity(
          productId: i['productId'] ?? '',
          productName: i['productName'] ?? '',
          quantity: i['quantity'] ?? 0,
          price: (i['price'] ?? 0).toDouble(),
        );
      }).toList();
    }

    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      timestamp: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'completed',
      items: itemsList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalAmount': totalAmount,
      'date': Timestamp.fromDate(timestamp),
      'status': status,
      'items': items.map((i) => {
        'productId': i.productId,
        'productName': i.productName,
        'quantity': i.quantity,
        'price': i.price,
      }).toList(),
    };
  }
}

