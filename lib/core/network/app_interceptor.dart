import 'dart:developer';

import 'package:dio/dio.dart';

import 'network_exception.dart';

class AppInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final uri = options.uri;
    final data = options.data;
    log(
      '[DIO][REQ] ${options.method} $uri',
      name: 'dio',
      error: null,
      stackTrace: null,
    );

    // Keep logs short: only log body if it's not too large.
    if (data != null) {
      log(
        '[DIO][REQ][DATA] ${data.toString().substring(0, data.toString().length.clamp(0, 500))}',
        name: 'dio',
      );
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    log(
      '[DIO][RES] ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}',
      name: 'dio',
    );

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    final readable = _mapDioExceptionToMessage(err);
    final wrapped = NetworkException(
      readable,
      statusCode: err.response?.statusCode,
    );

    log(
      '[DIO][ERR] ${wrapped.toString()}',
      name: 'dio',
    );

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: wrapped,
        message: readable,
        stackTrace: err.stackTrace,
      ),
    );
  }

  String _mapDioExceptionToMessage(DioException err) {
    // Try to surface server-provided message first.
    final serverMessage = _extractServerMessage(err);
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return serverMessage;
    }

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.sendTimeout:
        return 'Request could not be sent. Please check your connection.';
      case DioExceptionType.receiveTimeout:
        return 'Server is taking too long to respond.';
      case DioExceptionType.badCertificate:
        return 'Certificate error. Please try again later.';
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode != null) {
          return 'Request failed with status code $statusCode.';
        }
        return 'Request failed. Please try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check and try again.';
      case DioExceptionType.unknown:
        return 'Something went wrong. Please try again.';
    }
  }

  String? _extractServerMessage(DioException err) {
    final data = err.response?.data;

    if (data is Map) {
      final dynamic message = data['message'] ?? data['error'] ?? data['detail'];
      if (message is String) return message;
    }
    if (data is String) return data;

    return null;
  }
}
