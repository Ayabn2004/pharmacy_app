import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import '../services/order_service.dart';
import 'auth_provider.dart';

// Get all orders
final ordersProvider = FutureProvider<List<Order>>((ref) async {

  final user = ref.watch(authProvider);

  if (user == null) {
    return [];
  }

  return OrderService.getOrders(user.token);
});

// Get order details by ID
final orderDetailsProvider =
FutureProvider.family<Order, int>((ref, orderId) async {

  final user = ref.watch(authProvider);

  if (user == null) {
    throw Exception('User not authenticated');
  }

  return OrderService.getOrderDetails(
    user.token,
    orderId,
  );
});