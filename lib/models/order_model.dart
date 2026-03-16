import 'cart_model.dart';

enum OrderStatus { processing, confirmed, shipped, delivered, cancelled }

class OrderModel {
  final String id;
  final List<CartItem> items;
  final String deliveryAddress;
  final double total;
  final DateTime placedAt;
  final OrderStatus status;

  OrderModel({
    required this.id,
    required this.items,
    required this.deliveryAddress,
    required this.total,
    required this.placedAt,
    this.status = OrderStatus.processing,
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}
