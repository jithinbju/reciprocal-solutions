import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:reciprocalsolutions/data/models/product_model.dart';
import 'package:reciprocalsolutions/presentation/controllers/cart_controller.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('cart_controller_test_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  ProductModel buildProduct({
    required int id,
    required double price,
  }) {
    return ProductModel(
      id: id,
      title: 'Product $id',
      price: price,
      description: 'Description $id',
      category: 'Category',
      image: 'https://example.com/$id.png',
    );
  }

  test('calculates total price correctly', () async {
    const boxName = 'cart_test_total';
    final controller = CartController(boxName: boxName);
    final productA = buildProduct(id: 1, price: 10.0);
    final productB = buildProduct(id: 2, price: 15.5);

    await controller.addToCart(productA);
    await controller.addToCart(productA);
    await controller.addToCart(productB);

    expect(controller.totalPrice, 35.5);
    expect(controller.totalItems, 3);

    if (Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).close();
      await Hive.deleteBoxFromDisk(boxName);
    }
  });

  test('increment and decrement quantity updates cart correctly', () async {
    const boxName = 'cart_test_increment_decrement';
    final controller = CartController(boxName: boxName);
    final product = buildProduct(id: 10, price: 20.0);

    await controller.addToCart(product);
    expect(controller.cartItems[product.id]?.quantity, 1);

    await controller.incrementQuantity(product);
    expect(controller.cartItems[product.id]?.quantity, 2);

    await controller.decrementQuantity(product);
    expect(controller.cartItems[product.id]?.quantity, 1);

    await controller.decrementQuantity(product);
    expect(controller.cartItems.containsKey(product.id), isFalse);

    if (Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).close();
      await Hive.deleteBoxFromDisk(boxName);
    }
  });
}

