// lib/purifiers/data/api/user_api.dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:water_purifier_system_v2/core/utils/get_it.dart';
import 'package:water_purifier_system_v2/shared/data/models/user_model.dart';
import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';
import 'package:water_purifier_system_v2/core/network/api_client.dart';

class UserApi {
  final ApiClient _client;

  UserApi({ApiClient? client}) : _client = client ?? getIt<ApiClient>();

  Future<User> fetchCurrentUser() async {
    final response = await _client.get('/users/me', authenticated: true);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return User.fromJson(data);
    }

    if (response.statusCode == 400 || response.statusCode == 401) {
      throw ApiException(
        _errorDetail(response) ?? 'Authentication failed',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      'Failed to load user (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  /// FastAPI puts the error text in {"detail": "..."}; it is not always a string.
  String? _errorDetail(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final detail = data['detail'];
      return detail is String ? detail : null;
    } catch (_) {
      return null;
    }
  }

  void dispose() => _client.dispose();
}
