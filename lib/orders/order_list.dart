import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/order_provider.dart';
import 'order_details.dart';

class OrderList extends ConsumerWidget {
  const OrderList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final orders = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),

      body: orders.when(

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
                  ref.invalidate(ordersProvider);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),

        data: (orderList) {

          if (orderList.isEmpty) {
            return const Center(
              child: Text('You have no orders yet'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(ordersProvider);
              await ref.read(ordersProvider.future);
            },

            child: ListView.builder(
              padding: const EdgeInsets.all(12),

              itemCount: orderList.length,

              itemBuilder: (context, index) {

                final order = orderList[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),

                  child: ListTile(

                    leading: const CircleAvatar(
                      child: Icon(Icons.shopping_bag),
                    ),

                    title: Text(
                      'Order #${order.id}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [

                        const SizedBox(height: 5),

                        Text('Date: ${order.orderDate}'),

                        Text('Status: ${order.status}'),

                        Text(
                          'Total: ${order.totalPrice.toStringAsFixed(2)} DA',
                        ),
                      ],
                    ),

                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                    ),

                    onTap: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetails(
                            orderId: order.id,
                          ),
                        ),
                      );

                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}