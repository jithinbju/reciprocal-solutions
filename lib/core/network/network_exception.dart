/// A lightweight exception wrapper used by the networking layer.
///
/// Interceptors convert low-level `DioException`s into this type so the UI /
/// higher layers can show user-readable messages.
class NetworkException implements Exception {
  const NetworkException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() {
    if (statusCode == null) return 'NetworkException: $message';
    return 'NetworkException($statusCode): $message';
  }
}

