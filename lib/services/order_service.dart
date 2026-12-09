import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/order.dart';
import 'auth_service.dart';

class OrderService {
  static String get baseUrl => AuthService.baseUrl;

  static Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decode(
      http.Response response,
      ) {
    try {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    } catch (_) {
      throw Exception(
        'Invalid server response. HTTP ${response.statusCode}',
      );
    }
  }

  static Future<int> createOrder(
      String token,
      List<Map<String, dynamic>> items,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.post(
      Uri.parse('${baseUrl}orders/create.php'),
      headers: _headers(token),
      body: jsonEncode({
        'items': items,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = _decode(response);

    if ((response.statusCode == 200 ||
        response.statusCode == 201) &&
        data['success'] == true) {
      return int.parse(data['order_id'].toString());
    }

    throw Exception(
      data['message'] ?? 'Unable to create order',
    );
  }

  static Future<List<Order>> getOrders(
      String token,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.get(
      Uri.parse('${baseUrl}orders/get_all.php'),
      headers: _headers(token),
    ).timeout(const Duration(seconds: 30));

    final data = _decode(response);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      final List orders = data['orders'] ?? [];

      return orders.map((item) {
        return Order.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve orders',
    );
  }

  static Future<Order> getOrderDetails(
      String token,
      int orderId,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.get(
      Uri.parse(
        '${baseUrl}orders/get_one.php?id=$orderId',
      ),
      headers: _headers(token),
    ).timeout(const Duration(seconds: 30));

    final data = _decode(response);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return Order.fromJson(
        Map<String, dynamic>.from(data['order']),
      );
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve order details',
    );
  }
}