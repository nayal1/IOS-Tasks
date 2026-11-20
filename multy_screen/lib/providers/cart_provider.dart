
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<Product> _cartItems = [];

  // Return all products in the cart
  List<Product> get cartItems => List.unmodifiable(_cartItems);

  // Return the number of products in the cart
  int get itemCount => _cartItems.length;

  // Calculate the total price
  double get totalPrice {
    return _cartItems.fold(
      0,
      (total, product) => total + product.price,
    );
  }

  // Check if a product is already in the cart
  bool isInCart(int productId) {
    return _cartItems.any((item) => item.id == productId);
  }

  // Add or remove a product
  void toggleCart(Product product) {
    if (isInCart(product.id)) {
      removeFromCart(product.id);
    } else {
      _cartItems.add(product);
      notifyListeners();
    }
  }

  // Remove one product
  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.id == productId);
    notifyListeners();
  }

  // Remove all products
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
