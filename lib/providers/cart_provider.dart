import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, Product> _items = {};

  Map<String, Product> get items => {..._items};

  int get count => _items.length;

  // 1. Calculate Total of Original Prices (before discount)
  double get totalPrice {
    var total = 0.0;
    _items.forEach((key, item) {
      total += item.originalPrice * item.quantity;
    });
    return total;
  }

  // 2. Calculate Total Discount (Original - Selling Price)
  double get totalDiscount {
    var discount = 0.0;
    _items.forEach((key, item) {
      discount += (item.originalPrice - item.price) * item.quantity;
    });
    return discount;
  }

  // 3. Calculate GST (Assuming 12% on the discounted, actual selling price)
  double get totalTax {
    var taxableAmount = 0.0;
    _items.forEach((key, item) {
      taxableAmount += item.price * item.quantity;
    });
    return taxableAmount * 0.12; // 12% GST rate based on image
  }

  // 4. Grand Total = (Total Price - Discount) + GST
  double get grandTotal {
    return (totalPrice - totalDiscount) + totalTax;
  }

  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id,
            (existingItem) => Product(
          id: existingItem.id,
          name: existingItem.name,
          category: existingItem.category,
          weight: existingItem.weight,
          originalPrice: existingItem.originalPrice,
          price: existingItem.price,
          imageUrl: existingItem.imageUrl,
          quantity: existingItem.quantity + product.quantity,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
            () => Product(
          id: product.id,
          name: product.name,
          category: product.category,
          weight: product.weight,
          originalPrice: product.originalPrice,
          price: product.price,
          imageUrl: product.imageUrl,
          quantity: product.quantity,
        ),
      );
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int newQuantity) {
    if (_items.containsKey(productId) && newQuantity > 0) {
      _items.update(
        productId,
            (existingItem) => Product(
          id: existingItem.id,
          name: existingItem.name,
          category: existingItem.category,
          weight: existingItem.weight,
          originalPrice: existingItem.originalPrice,
          price: existingItem.price,
          imageUrl: existingItem.imageUrl,
          quantity: newQuantity,
        ),
      );
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}