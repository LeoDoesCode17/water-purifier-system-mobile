// lib/core/network/api_exception.dart

/// Error thrown by the data layer. The [message] is safe to show to the user.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
