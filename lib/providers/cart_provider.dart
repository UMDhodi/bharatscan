import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, Product> _items = {};

  List<Product> get items => _items.values.toList();

  // --- GETTERS FOR PRICE CALCULATION ---
  double get totalBasePrice => _items.values.fold(0, (sum, i) => sum + (i.basePrice * i.quantity));

  double get totalFinalPrice => _items.values.fold(0, (sum, i) => sum + (i.finalPrice * i.quantity));

  double get totalAmount => totalFinalPrice;

  double get totalSavings => totalBasePrice - totalFinalPrice;

  double get totalTaxAmount {
    return _items.values.fold(0, (sum, i) {
      double taxPerItem = i.finalPrice * (i.gstPercent / (100 + i.gstPercent));
      return sum + (taxPerItem * i.quantity);
    });
  }

  // --- CORE METHODS ---

  // 1. ADD OR INCREMENT
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items.update(product.id, (existing) => Product(
        id: existing.id,
        name: existing.name,
        basePrice: existing.basePrice,
        finalPrice: existing.finalPrice,
        category: existing.category,
        gstPercent: existing.gstPercent,
        quantity: existing.quantity + 1,
        stock: existing.stock,
        imageUrl: existing.imageUrl,
      ));
    } else {
      _items.putIfAbsent(product.id, () => product);
    }
    notifyListeners();
  }

  // 2. FIX: REMOVE SINGLE ITEM (Minus Button)
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(productId, (existing) => Product(
        id: existing.id,
        name: existing.name,
        basePrice: existing.basePrice,
        finalPrice: existing.finalPrice,
        category: existing.category,
        gstPercent: existing.gstPercent,
        quantity: existing.quantity - 1,
        stock: existing.stock,
        imageUrl: existing.imageUrl,
      ));
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // 3. FIX: REMOVE ITEM (Trash Icon)
  void removeItem(String productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      notifyListeners();
    }
  }

  // 4. FIX: CLEAR CART (Reset Button)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}