class OrderItemModel {
  final String id;
  final String title;
  final double price;
  final int quantity;
  final String? image;

  OrderItemModel({
    required this.id,
    required this.title,
    required this.price,
    required this.quantity,
     this.image,
  });
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      image: json['image'] as String?,
    );
  }
}
