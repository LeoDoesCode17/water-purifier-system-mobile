// lib/core/network/api_client.dart
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;
import 'package:water_purifier_system_v2/auth/data/utils/token_storage.dart';
import 'package:water_purifier_system_v2/core/constants/api_config.dart';
import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';

/// Shared HTTP layer: base URL, timeout, error mapping, the auth header and
/// automatic token refresh. API classes (AuthApi, UserApi, ...) only describe
/// endpoints on top of it.
class ApiClient {
  final http.Client _http;
  final TokenStorage _tokenStorage;
  final String _baseUrl;

  /// Asks for a new access token. Returns true if it worked, false if the
  /// session can't be renewed. Set in main.dart (AuthRepository.refreshSession),
  /// so this class doesn't need to know the refresh endpoint.
  Future<bool> Function()? refreshSession;

  /// Called when the session can no longer be renewed (refresh failed or the
  /// new token was rejected too). Set in main.dart (AuthProvider).
  void Function()? onUnauthorized;

  /// Parallel requests that all get 401 share one refresh call. Important if
  /// the backend rotates refresh tokens: the old one only works once.
  Future<bool>? _refreshInFlight;

  ApiClient({
    http.Client? httpClient,
    TokenStorage? tokenStorage,
    this._baseUrl = ApiConfig.baseUrl,
  }) : _http = httpClient ?? http.Client(),
       _tokenStorage = tokenStorage ?? TokenStorage();

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  /// GET [path]. With [authenticated], adds the Bearer token.
  Future<http.Response> get(String path, {bool authenticated = false}) {
    return _request(
      (headers) => _http.get(_uri(path), headers: headers),
      authenticated: authenticated,
    );
  }

  /// POST [body] to [path] as application/x-www-form-urlencoded.
  Future<http.Response> postForm(
    String path,
    Map<String, String> body, {
    bool authenticated = false,
  }) {
    return _request(
      (headers) => _http.post(_uri(path), headers: headers, body: body),
      authenticated: authenticated,
    );
  }

  /// POST [body] to [path] as JSON (Content-Type: application/json).
  Future<http.Response> postJson(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) {
    return _request(
      (headers) => _http.post(
        _uri(path),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
      authenticated: authenticated,
    );
  }

  Future<http.Response> patchJson(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) {
    return _request(
      ((headers) => _http.patch(
        _uri(path),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )),
      authenticated: authenticated,
    );
  }

  /// Sends the request. For authenticated calls: on 401, refresh the access
  /// token and retry exactly once.
  Future<http.Response> _request(
    Future<http.Response> Function(Map<String, String> headers) send, {
    required bool authenticated,
  }) async {
    if (!authenticated) return _guarded(() => send(const {}));

    final response = await _guarded(() async => send(await _authHeaders()));
    if (response.statusCode != 401) return response;

    // Access token rejected: try to renew it.
    if (!await _refreshAccessToken()) {
      onUnauthorized?.call();
      return response;
    }

    final retried = await _guarded(() async => send(await _authHeaders()));
    if (retried.statusCode == 401) onUnauthorized?.call();
    return retried;
  }

  Future<bool> _refreshAccessToken() {
    final refresh = refreshSession;
    if (refresh == null) return Future.value(false);

    return _refreshInFlight ??= refresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null) {
      throw ApiException('You are not logged in', statusCode: 401);
    }
    return {'Authorization': 'Bearer $token'};
  }

  /// Applies the timeout and turns network errors into [ApiException].
  Future<http.Response> _guarded(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(ApiConfig.timeout);
    } on TimeoutException catch (e) {
      developer.log('Request timed out', name: 'network', error: e);
      throw ApiException('Server took too long to respond');
    } on http.ClientException catch (e) {
      // The user-facing message is generic, so log the real cause here.
      developer.log('Request failed', name: 'network', error: e);
      throw ApiException('Cannot reach the server');
    }
  }

  void dispose() => _http.close();

  // TODO: Add patch, update, and delete methode
}
