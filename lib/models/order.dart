class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => quantity * unitPrice;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: int.parse(json['product_id'].toString()),
      productName: json['product_name'] ?? '',
      quantity: int.parse(json['quantity'].toString()),
      unitPrice: double.parse(json['unit_price'].toString()),
    );
  }
}

class Order {
  final int id;
  final int userId;
  final String orderDate;
  final double totalPrice;
  final String status;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.userId,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      orderDate: json['order_date'] ?? '',
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status'] ?? 'pending',
      items: (json['items'] as List? ?? [])
          .map((item) => OrderItem.fromJson(
        Map<String, dynamic>.from(item),
      ))
          .toList(),
    );
  }
}
