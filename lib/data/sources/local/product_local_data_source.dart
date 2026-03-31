import 'package:hive/hive.dart';

import '../../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> saveProducts(List<ProductModel> products);
  Future<List<ProductModel>> getProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  ProductLocalDataSourceImpl({
    String boxName = _defaultBoxName,
  }) : _boxFuture = Hive.isBoxOpen(boxName)
            ? Future<Box<dynamic>>.value(Hive.box(boxName))
            : Hive.openBox(boxName);

  final Future<Box<dynamic>> _boxFuture;
  static const String _defaultBoxName = 'products_cache';
  static const String _productsKey = 'products';

  @override
  Future<void> saveProducts(List<ProductModel> products) async {
    final box = await _boxFuture;
    final rawList = products.map((product) => product.toJson()).toList();
    await box.put(_productsKey, rawList);
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    final box = await _boxFuture;
    final cached = box.get(_productsKey);

    if (cached is! List) {
      return <ProductModel>[];
    }

    return cached
        .whereType<Map>()
        .map(
          (item) => ProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}

