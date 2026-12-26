// lib/auth/data/models/auth_tokens.dart

/// The token pair returned by the backend on login / refresh.
class AuthTokens {
  final String accessToken;
  final String refreshToken;

  const AuthTokens({required this.accessToken, required this.refreshToken});
}
