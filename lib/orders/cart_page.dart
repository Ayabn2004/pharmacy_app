import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../services/order_service.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  bool isLoading = false;

  Future<void> submitOrder() async {
    final cart = ref.read(cartProvider);
    final user = ref.read(authProvider);

    if (user == null) {
      showMessage('Please login first');
      return;
    }

    if (cart.isEmpty) {
      showMessage('Your cart is empty');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Prepare all cart items for the REST API
      final items = cart.map((item) {
        return {
          'product_id': item.product.id,
          'quantity': item.quantity,
        };
      }).toList();

      // Send the complete order to the database
      final orderId = await OrderService.createOrder(
        user.token,
        items,
      );

      // Refresh orders and products
      ref.invalidate(ordersProvider);
      ref.invalidate(productsProvider);

      // Clear the shopping cart after success
      ref.read(cartProvider.notifier).clearCart();

      if (!mounted) return;

      showMessage('Order #$orderId placed successfully');

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      showMessage('Order failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final totalPrice = cartNotifier.totalPrice;
    final totalItems = cartNotifier.totalItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shopping Cart'),
      ),
      body: cart.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              'Your cart is empty',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Cart products
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: cart.length,
              itemBuilder: (context, index) {
                final item = cart[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade50,
                            child: Icon(
                              Icons.medication,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          title: Text(
                            item.product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${item.product.price.toStringAsFixed(2)} DA / unit',
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            tooltip: 'Remove product',
                            onPressed: () {
                              cartNotifier.removeProduct(
                                item.product.id,
                              );
                            },
                          ),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            // Quantity controls
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    cartNotifier.decreaseQuantity(
                                      item.product.id,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                  ),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  onPressed:
                                  item.quantity <
                                      item.product.quantity
                                      ? () {
                                    cartNotifier.increaseQuantity(
                                      item.product.id,
                                    );
                                  }
                                      : null,
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                  ),
                                ),
                              ],
                            ),
                            // Subtotal
                            Text(
                              '${item.subtotal.toStringAsFixed(2)} DA',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Order summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: const Border(
                top: BorderSide(color: Colors.grey),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Items'),
                    Text('$totalItems'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Price',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${totalPrice.toStringAsFixed(2)} DA',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                    isLoading || cart.isEmpty ? null : submitOrder,
                    icon: const Icon(Icons.shopping_bag),
                    label: isLoading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text('Confirm Order'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}