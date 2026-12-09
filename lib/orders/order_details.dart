import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/order_provider.dart';

class OrderDetails extends ConsumerWidget {
  final int orderId;

  const OrderDetails({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final order = ref.watch(
      orderDetailsProvider(orderId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
      ),

      body: order.when(

        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(
                    orderDetailsProvider(orderId),
                  );
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),

        data: (order) {

          return Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Text('Date: ${order.orderDate}'),

                const SizedBox(height: 10),

                Text(
                  'Status: ${order.status}',
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),

                const Divider(height: 30),

                const Text(
                  'Ordered Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: ListView.builder(
                    itemCount: order.items.length,

                    itemBuilder: (context, index) {

                      final item = order.items[index];

                      return Card(
                        child: ListTile(
                          title: Text(item.productName),

                          subtitle: Text(
                            'Quantity: ${item.quantity}',
                          ),

                          trailing: Text(
                            '${item.subtotal.toStringAsFixed(2)} DA',
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Divider(),

                Text(
                  'Total: ${order.totalPrice.toStringAsFixed(2)} DA',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}