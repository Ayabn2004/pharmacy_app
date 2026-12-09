
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import 'auth_provider.dart';

final productsProvider =
FutureProvider<List<Product>>((ref) async {
  final user = ref.watch(authProvider);

  if (user == null) {
    throw Exception('Please login first');
  }

  return ProductService.getProducts(user.token);
});