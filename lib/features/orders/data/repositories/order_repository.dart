import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderRepository {
  final _client = Supabase.instance.client;
  String get currentUserId => _client.auth.currentUser!.id;
  Future<List<OrderModel>> getMyOrders() async {
    final response = await _client
        .from('orders')
        .select(
          '*, order_items(*), buyer:profiles!buyer_id(full_name, phone_number), seller:profiles!seller_id(full_name, phone_number)',
        )
        .order('created_at', ascending: false);

    return response.map((json) => OrderModel.fromJson(json)).toList();
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    final response = await _client
        .from('orders')
        .update({'status': status.name})
        .eq('id', orderId)
        .select();

    if (response.isEmpty) {
      throw Exception('Order not found or status was not updated');
    }
  }

  RealtimeChannel subscribeToOrders(void Function() onChange) {
    return _client
        .channel('orders-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (payload) {
            onChange();
          },
        )
        .subscribe();
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
