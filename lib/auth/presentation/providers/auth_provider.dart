// lib/auth/presentation/providers/auth_provider.dart

import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:water_purifier_system_v2/auth/data/models/auth_tokens.dart';
import 'package:water_purifier_system_v2/shared/data/models/user_model.dart';
import 'package:water_purifier_system_v2/auth/data/utils/token_storage.dart';
import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';
import 'package:water_purifier_system_v2/core/network/api_client.dart';
import 'package:water_purifier_system_v2/core/utils/get_it.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider();

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _sessionExpired = true;

  AuthStatus get status => _status;
  User? get user => _user;

  // Auth repo functionality
  Future<bool> _hasToken() async {
    final tokenStorage = getIt<TokenStorage>();
    final accessToken = await tokenStorage.readAccessToken();
    final refreshToken = await tokenStorage.readRefreshToken();
    return accessToken != null && refreshToken != null;
  }

  Future<void> _clearSession() async {
    final tokenStorage = getIt<TokenStorage>();
    tokenStorage.clear();
  }

  Future<void> _login({
    required String username,
    required String password,
  }) async {
    final tokens = await _requestToken(username: username, password: password);
    await getIt<TokenStorage>().saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }

  Future<void> _logout() async {
    final tokenStorage = getIt<TokenStorage>();
    try {
      final refreshToken = await tokenStorage.readRefreshToken();
      if (refreshToken != null) {
        final response = await getIt<ApiClient>().postJson('/logout', {
          'refresh_token': refreshToken,
        });

        if (response.statusCode >= 200 && response.statusCode < 300) return;

        throw ApiException(
          'Logout failed (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on ApiException catch (e) {
      // exception occure
      developer.log('Server logout failed: ${e.message}', name: 'auth');
    } finally {
      await tokenStorage.clear();
    }
  }

  Future<bool> refreshSession() async {
    final tokenStorage = getIt<TokenStorage>();
    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null) return false;

    final tokens = await _refreshTokens(refreshToken);
    if (tokens == null) return false;

    developer.log('Tokens: $refreshToken', name: 'network');

    await tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    return true;
  }

  // Auth api functionality
  AuthTokens _parseTokens(String body, {String? fallbackRefreshToken}) {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final accessToken = data['access_token'] as String?;
    final refreshToken =
        (data['refresh_token'] as String?) ?? fallbackRefreshToken;

    if (accessToken == null || refreshToken == null) {
      throw ApiException('Invalid response from server');
    }

    return AuthTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  Future<AuthTokens?> _refreshTokens(String refreshToken) async {
    const String refreshPath = '/refresh';
    final apiClient = getIt<ApiClient>();
    final response = await apiClient.postJson(refreshPath, {
      'refresh_token': refreshToken,
    });

    if (response.statusCode == 200) {
      // If the backend doesn't rotate refresh tokens, keep the current one.
      return _parseTokens(response.body, fallbackRefreshToken: refreshToken);
    }

    if (response.statusCode == 400 ||
        response.statusCode == 401 ||
        response.statusCode == 403) {
      return null;
    }

    throw ApiException(
      'Could not refresh session (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  Future<AuthTokens> _requestToken({
    required String username,
    required String password,
  }) async {
    final response = await getIt<ApiClient>().postForm('/token', {
      'grant_type': 'password',
      'username': username,
      'password': password,
    });

    if (response.statusCode == 200) {
      return _parseTokens(response.body);
    }

    if (response.statusCode == 400 || response.statusCode == 401) {
      throw ApiException(
        'Incorrect username or password',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      'Login failed (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  // User api functionality
  String? _errorDetail(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final detail = data['detail'];
      return detail is String ? detail : null;
    } catch (_) {
      return null;
    }
  }

  Future<User> _fetchCurrentUser() async {
    final response = await getIt<ApiClient>().get(
      '/users/me',
      authenticated: true,
    );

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

  /// Call once at app start: restores the session from the saved token.
  Future<void> loadSession() async {
    if (!await _hasToken()) {
      _update(AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await _fetchCurrentUser();
      _update(AuthStatus.authenticated, user: user);
    } on ApiException catch (e) {
      developer.log('Restore session failed: ${e.message}', name: 'auth');
      // Token rejected by the server -> it is useless, remove it.
      // Other errors (e.g. server unreachable) keep the token.
      if (e.statusCode == 400 || e.statusCode == 401) {
        await _clearSession();
      }
      _update(AuthStatus.unauthenticated);
    }
  }

  /// Throws [ApiException] on failure so the login screen can show the message.
  Future<void> login({
    required String username,
    required String password,
  }) async {
    await _login(username: username, password: password);
    final user = await _fetchCurrentUser();
    _update(AuthStatus.authenticated, user: user);
  }

  Future<void> logout() async {
    await _logout();
    _update(AuthStatus.unauthenticated);
  }

  /// Called by ApiClient when the server rejects the token (HTTP 401).
  /// Ignored unless we are logged in, so it doesn't interfere with
  /// loadSession() at startup or a wrong-password login.
  Future<void> handleSessionExpired() async {
    if (_status != AuthStatus.authenticated) return;

    developer.log('Session expired', name: 'auth');
    await _clearSession();
    _sessionExpired = true;
    _update(AuthStatus.unauthenticated);
  }

  /// The login screen calls this once to show "session expired" a single time.
  bool consumeSessionExpired() {
    final expired = _sessionExpired;
    _sessionExpired = false;
    return expired;
  }

  void _update(AuthStatus status, {User? user}) {
    _status = status;
    _user = user;
    notifyListeners();
  }
}
