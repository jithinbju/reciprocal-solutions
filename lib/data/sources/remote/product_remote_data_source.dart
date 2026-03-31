import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl({
    Dio? dio,
  }) : _dio = dio ?? DioClient().instance;

  final Dio _dio;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final response = await _dio.get('/products');
    final data = response.data;

    if (data is! List) {
      throw const FormatException('Invalid response format for products.');
    }

    return data
        .whereType<Map>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

