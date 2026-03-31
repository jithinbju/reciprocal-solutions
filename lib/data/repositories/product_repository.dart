import 'package:dio/dio.dart';

import '../models/product_model.dart';
import '../sources/local/product_local_data_source.dart';
import '../sources/remote/product_remote_data_source.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> getProducts();
  Future<List<ProductModel>> getCachedProducts();
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final products = await _remoteDataSource.fetchProducts();
      await _localDataSource.saveProducts(products);
      return products;
    } on DioException {
      return _localDataSource.getProducts();
    }
  }

  @override
  Future<List<ProductModel>> getCachedProducts() {
    return _localDataSource.getProducts();
  }
}

