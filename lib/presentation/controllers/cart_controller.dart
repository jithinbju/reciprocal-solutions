import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../data/models/product_model.dart';

class CartController extends ChangeNotifier {
  static const String _defaultBoxName = 'cart_box';
  static const String _cartKey = 'cart_items';
  static const int _defaultMaxStockPerItem = 5;

  final int _maxStockPerItem;
  final Future<Box<dynamic>> _boxFuture;

  final Map<int, CartItem> _cartItems = <int, CartItem>{};

  Map<int, CartItem> get cartItems => Map<int, CartItem>.unmodifiable(_cartItems);

  double get totalPrice => _cartItems.values.fold<double>(
        0.0,
        (total, item) => total + (item.product.price * item.quantity),
      );

  int get totalItems => _cartItems.values.fold<int>(
        0,
        (total, item) => total + item.quantity,
      );

  CartController({
    String boxName = _defaultBoxName,
    int maxStockPerItem = _defaultMaxStockPerItem,
  })  : _maxStockPerItem = maxStockPerItem,
        _boxFuture = Hive.isBoxOpen(boxName)
            ? Future<Box<dynamic>>.value(Hive.box(boxName))
            : Hive.openBox(boxName) {
    _restoreCartFromCache();
  }

  Future<void> addToCart(ProductModel product) async {
    final existing = _cartItems[product.id];
    if (existing == null) {
      _cartItems[product.id] = CartItem(product: product, quantity: 1);
      notifyListeners();
      await _persistCart();
      return;
    }

    if (existing.quantity >= _maxStockPerItem) {
      return;
    }

    _cartItems[product.id] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
    await _persistCart();
  }

  Future<void> removeFromCart(ProductModel product) async {
    _cartItems.remove(product.id);
    notifyListeners();
    await _persistCart();
  }

  Future<void> incrementQuantity(ProductModel product) async {
    final item = _cartItems[product.id];
    if (item == null || item.quantity >= _maxStockPerItem) {
      return;
    }

    _cartItems[product.id] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
    await _persistCart();
  }

  Future<void> decrementQuantity(ProductModel product) async {
    final item = _cartItems[product.id];
    if (item == null) {
      return;
    }

    if (item.quantity <= 1) {
      _cartItems.remove(product.id);
      notifyListeners();
      await _persistCart();
      return;
    }

    _cartItems[product.id] = item.copyWith(quantity: item.quantity - 1);
    notifyListeners();
    await _persistCart();
  }

  Future<void> _restoreCartFromCache() async {
    final box = await _boxFuture;
    final cached = box.get(_cartKey);

    if (cached is! List) {
      return;
    }

    final restored = <int, CartItem>{};
    for (final raw in cached.whereType<Map>()) {
      final item = CartItem.fromJson(Map<String, dynamic>.from(raw));
      restored[item.product.id] = item;
    }

    _cartItems
      ..clear()
      ..addAll(restored);
    notifyListeners();
  }

  Future<void> _persistCart() async {
    final box = await _boxFuture;
    final data = _cartItems.values.map((item) => item.toJson()).toList();
    await box.put(_cartKey, data);
  }
}

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final ProductModel product;
  final int quantity;

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productMap = json['product'];
    return CartItem(
      product: ProductModel.fromJson(
        productMap is Map<String, dynamic>
            ? productMap
            : Map<String, dynamic>.from(productMap as Map),
      ),
      quantity: (json['quantity'] as int?) ?? 1,
    );
  }
}

