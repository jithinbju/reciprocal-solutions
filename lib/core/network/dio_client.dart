import 'package:dio/dio.dart';

import 'app_interceptor.dart';

class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    )..interceptors.add(AppInterceptor());
  }

  late final Dio _dio;

  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  Dio get instance => _dio;

  static const String _baseUrl = 'https://fakestoreapi.com/';
}
