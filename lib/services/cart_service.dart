// cart_service.dart
// Thin service layer — business logic that doesn't belong in the provider.
// Extend this to persist the cart locally (shared_preferences / Hive) or sync
// it with a remote API.

import '../models/cart_model.dart';
import '../models/product_model.dart';

class CartService {
  // Validate that the requested size / color combination is still in stock.
  bool isAvailable(ProductModel product, String size, String color) {
    return product.sizes.contains(size) && product.colors.contains(color);
  }

  // Build a simple summary string for analytics / order confirmation.
  String buildOrderSummary(CartModel cart) {
    final buffer = StringBuffer();
    for (final item in cart.items) {
      buffer.writeln(
        '${item.product.name} × ${item.quantity} '
        '(${item.selectedSize}, ${item.selectedColor}) — '
        '\$${item.totalPrice.toStringAsFixed(2)}',
      );
    }
    buffer.writeln('Shipping: \$${cart.shipping.toStringAsFixed(2)}');
    buffer.writeln('Total: \$${cart.total.toStringAsFixed(2)}');
    return buffer.toString();
  }
}
