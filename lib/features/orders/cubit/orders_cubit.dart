import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';
import 'package:souqna/features/orders/data/repositories/order_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrderRepository _repo;
  RealtimeChannel? _channel;
  int _requestId = 0;
  OrdersCubit(this._repo) : super(OrdersLoading());
  Future<void> fetchOrders() async {
    _channel ??= _repo.subscribeToOrders(fetchOrders);
    final requestId = ++_requestId;
    if (state is! OrdersLoaded) emit(OrdersLoading());
    try {
      final orders = await _repo.getMyOrders();
      if (isClosed || requestId != _requestId) return;
      emit(OrdersLoaded(orders: orders, userId: _repo.currentUserId));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;
      if (state is! OrdersLoaded) {
        emit(OrderError(errorMessage: e.toString()));
      }
    }
  }

  @override
  Future<void> close() {
    final channel = _channel;
    if (channel != null) {
      _repo.unsubscribe(channel);
    }
    return super.close();
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    try {
      await _repo.updateStatus(orderId, status);
      if (isClosed) return;
      await fetchOrders();
    } catch (e) {
      if (isClosed) return;
      if (state is OrdersLoaded) {
        emit(
          OrdersActionFailed(
            errorMessage: 'تعذر نحديث حالة الطلب.',
            orders: (state as OrdersLoaded).orders,
            userId: (state as OrdersLoaded).userId,
          ),
        );
      }
    }
  }
}
