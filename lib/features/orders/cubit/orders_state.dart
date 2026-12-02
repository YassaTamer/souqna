part of 'orders_cubit.dart';

@immutable
sealed class OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;
  final String userId;
  List<OrderModel> get buyerOrders =>
      orders.where((order) => order.buyerId == userId).toList();
  List<OrderModel> get sellerOrders =>
      orders.where((order) => order.sellerId == userId).toList();
  OrdersLoaded({required this.orders, required this.userId});
}

class OrdersActionFailed extends OrdersLoaded {
  final String errorMessage;
  OrdersActionFailed({
    required this.errorMessage,
    required super.orders,
    required super.userId,
  });
}

class OrderError extends OrdersState {
  final String errorMessage;
  OrderError({required this.errorMessage});
}
