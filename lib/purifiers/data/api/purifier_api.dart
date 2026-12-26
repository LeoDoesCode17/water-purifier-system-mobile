// lib/purifiers/data/api/purifier_api.dart

import 'dart:convert';

import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';
import 'package:water_purifier_system_v2/core/network/api_client.dart';
import 'package:water_purifier_system_v2/core/utils/get_it.dart';
import 'package:water_purifier_system_v2/purifiers/data/models/purifier_model.dart';
import 'package:http/http.dart' as http;

class PurifierApi {
  final ApiClient _client;

  PurifierApi({ApiClient? client}) : _client = client ?? getIt<ApiClient>();

  Future<List<Purifier>> fetchPurifiers({required String userId}) async {
    final response = await _client.get(
      '/purifiers/owned/$userId',
      authenticated: true,
    );

    if (response.statusCode == 200) {
      final jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => Purifier.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 400 || response.statusCode == 401) {
      throw ApiException(
        _errorDetail(response) ?? 'Authentication failed',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 404) {
      throw ApiException(
        _errorDetail(response) ?? 'Not owned any machines',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      'Failed to load user (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  String? _errorDetail(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final detail = data['detail'];
      return detail is String ? detail : null;
    } catch (_) {
      return null;
    }
  }
}
