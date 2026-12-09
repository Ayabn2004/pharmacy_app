import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../services/order_service.dart';

class CreateOrder extends ConsumerStatefulWidget {
  final Product product;

  const CreateOrder({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<CreateOrder> createState() => _CreateOrderState();
}

class _CreateOrderState extends ConsumerState<CreateOrder> {
  int quantity = 1;
  bool isLoading = false;

  double get totalPrice =>
      widget.product.price * quantity;

  Future<void> submitOrder() async {
    final user = ref.read(authProvider);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first'),
        ),
      );
      return;
    }

    if (quantity <= 0 ||
        quantity > widget.product.quantity) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await OrderService.createOrder(
        user.token,
        [
          {
            'product_id': widget.product.id,
            'quantity': quantity,
          }
        ],
      );

      ref.invalidate(ordersProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order placed successfully'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Order'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product.name,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              'Unit Price: ${widget.product.price.toStringAsFixed(2)} DA',
            ),

            const SizedBox(height: 10),

            Text(
              'Available Stock: ${widget.product.quantity}',
            ),

            const SizedBox(height: 30),

            const Text(
              'Select Quantity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () {
                    setState(() {
                      quantity--;
                    });
                  }
                      : null,
                  icon: const Icon(Icons.remove),
                ),

                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 20,
                  ),
                ),

                IconButton(
                  onPressed:
                  quantity < widget.product.quantity
                      ? () {
                    setState(() {
                      quantity++;
                    });
                  }
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const Divider(),

            const SizedBox(height: 15),

            Text(
              'Total Price: ${totalPrice.toStringAsFixed(2)} DA',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitOrder,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Confirm Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
