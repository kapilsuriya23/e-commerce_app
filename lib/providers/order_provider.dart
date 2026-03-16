import 'package:flutter/foundation.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => List.unmodifiable(_orders);

  bool get hasOrders => _orders.isNotEmpty;

  /// Called from CheckoutScreen after successful payment.
  OrderModel placeOrder({
    required List<CartItem> items,
    required String deliveryAddress,
    required double total,
  }) {
    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      items: List.from(items),
      deliveryAddress: deliveryAddress,
      total: total,
      placedAt: DateTime.now(),
      status: OrderStatus.confirmed,
    );
    _orders.insert(0, order); // newest first
    notifyListeners();
    return order;
  }
}
