
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'auth_service.dart';

class ProductService {
  static String get baseUrl => AuthService.baseUrl;

  static Map<String, String> headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> decodeResponse(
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

  static Future<List<Product>> getProducts(
      String token,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.get(
      Uri.parse('${baseUrl}products/get_all.php'),
      headers: headers(token),
    ).timeout(const Duration(seconds: 30));

    final data = decodeResponse(response);

    if (response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Cannot load products',
      );
    }

    final List products = data['products'] ?? [];

    return products.map((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  static Future<void> addProduct(
      String token,
      String name,
      String description,
      double price,
      int quantity,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.post(
      Uri.parse('${baseUrl}products/add.php'),
      headers: headers(token),
      body: jsonEncode({
        'name': name,
        'description': description,
        'price': price,
        'quantity': quantity,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = decodeResponse(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Add failed',
      );
    }
  }

  static Future<void> updateProduct(
      String token,
      int id,
      String name,
      String description,
      double price,
      int quantity,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.put(
      Uri.parse('${baseUrl}products/update.php'),
      headers: headers(token),
      body: jsonEncode({
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'quantity': quantity,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = decodeResponse(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Update failed',
      );
    }
  }

  static Future<void> deleteProduct(
      String token,
      int id,
      ) async {
    final client = await AuthService.secureClient;

    final response = await client.delete(
      Uri.parse('${baseUrl}products/delete.php'),
      headers: headers(token),
      body: jsonEncode({
        'id': id,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = decodeResponse(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Delete failed',
      );
    }
  }
}