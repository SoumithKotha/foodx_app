// lib/cart_provider.dart
import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String service;
  final String category;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.service,
    required this.category,
    required this.price,
    this.quantity = 1,
  });

  double get totalPrice => price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  int    get totalQuantity => _items.values.fold(0, (s, i) => s + i.quantity);
  double get subtotal      => _items.values.fold(0.0, (s, i) => s + i.totalPrice);
  double get tax           => double.parse((subtotal * 0.05).toStringAsFixed(2));
  double get grandTotal    => subtotal + tax;

  int    quantityOf(String id) => _items[id]?.quantity ?? 0;
  bool   hasItem(String id)    => _items.containsKey(id);

  void addItem(CartItem item) {
    if (_items.containsKey(item.id)) {
      _items[item.id]!.quantity++;
    } else {
      _items[item.id] = item;
    }
    notifyListeners();
  }

  void increment(String id) {
    if (!_items.containsKey(id)) return;
    _items[id]!.quantity++;
    notifyListeners();
  }

  void decrement(String id) {
    if (!_items.containsKey(id)) return;
    _items[id]!.quantity--;
    if (_items[id]!.quantity <= 0) _items.remove(id);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}