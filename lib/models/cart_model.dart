import 'product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  String selectedSize;
  String selectedColor;

  CartItem({
    required this.product,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedColor,
  });

  double get totalPrice => product.price * quantity;

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
    String? selectedSize,
    String? selectedColor,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
    );
  }
}

class CartModel {
  final List<CartItem> items;

  CartModel({this.items = const []});

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get shipping => items.isEmpty ? 0.0 : 5.99;

  double get total => subtotal + shipping;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
