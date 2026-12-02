import 'package:souqna/features/orders/data/models/order_item_model.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';

class OrderModel {
  final String id;
  final int orderNumber;
  final String buyerId;
  final String sellerId;
  final OrderStatus status;
  final double total;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItemModel> items;
  final String? buyerName;
  final String? buyerPhone;
  final String? sellerName;
  final String? sellerPhone;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.buyerId,
    required this.sellerId,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    this.buyerName,
    this.buyerPhone,
    this.sellerName,
    this.sellerPhone,
  });

  String get orderLabel => 'SOQ-$orderNumber';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final buyer = json['buyer'] as Map<String, dynamic>?;
    final seller = json['seller'] as Map<String, dynamic>?;

    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['order_number'] as int,
      buyerId: json['buyer_id'] as String,
      sellerId: json['seller_id'] as String,
      status: OrderStatus.values.byName(json['status'] as String),
      total: (json['total'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
      items: (json['order_items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      buyerName: buyer?['full_name'] as String?,
      buyerPhone: buyer?['phone_number'] as String?,
      sellerName: seller?['full_name'] as String?,
      sellerPhone: seller?['phone_number'] as String?,
    );
  }
}
