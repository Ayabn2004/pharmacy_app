import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../models/cart_item.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  // Add product to cart
  void addProduct(Product product) {
    if (product.quantity <= 0) return;

    final existingIndex = state.indexWhere(
          (item) => item.product.id == product.id,
    );

    if (existingIndex != -1) {
      // Already in cart: increase quantity if stock allows
      increaseQuantity(product.id);
    } else {
      state = [
        ...state,
        CartItem(product: product, quantity: 1),
      ];
    }
  }

  // Increase quantity
  void increaseQuantity(int productId) {
    final index = state.indexWhere(
          (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final item = state[index];

    if (item.quantity >= item.product.quantity) return;

    final updatedItem = CartItem(
      product: item.product,
      quantity: item.quantity + 1,
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updatedItem else state[i],
    ];
  }

  // Decrease quantity
  void decreaseQuantity(int productId) {
    final index = state.indexWhere(
          (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final item = state[index];

    if (item.quantity <= 1) {
      removeProduct(productId);
      return;
    }

    final updatedItem = CartItem(
      product: item.product,
      quantity: item.quantity - 1,
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updatedItem else state[i],
    ];
  }

  // Remove product
  void removeProduct(int productId) {
    state = state
        .where((item) => item.product.id != productId)
        .toList();
  }

  // Clear cart
  void clearCart() {
    state = [];
  }

  // Calculate total
  double get totalPrice {
    return state.fold(
      0.0,
          (total, item) => total + item.subtotal,
    );
  }

  // Total number of items
  int get totalItems {
    return state.fold(
      0,
          (total, item) => total + item.quantity,
    );
  }
}

final cartProvider =
NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);