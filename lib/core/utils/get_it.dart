// lib/core/utils/get_it.dart

// execute : flutter pub add get_it:^9.3.0

import 'package:get_it/get_it.dart';
import 'package:water_purifier_system_v2/auth/data/utils/token_storage.dart';
import 'package:water_purifier_system_v2/core/network/api_client.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerSingleton<TokenStorage>(TokenStorage());
  final tokenStorage = getIt<TokenStorage>();
  getIt.registerSingleton<ApiClient>(ApiClient(tokenStorage: tokenStorage));
}
