// lib/purifiers/presentation/providers/purifier_provider.dart

import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';
import 'package:water_purifier_system_v2/purifiers/data/api/purifier_api.dart';
import 'package:water_purifier_system_v2/purifiers/data/models/purifier_model.dart';

class PurifierProvider extends ChangeNotifier {
  final PurifierApi purifierApi;

  PurifierProvider({required this.purifierApi});

  List<Purifier>? _purifiers;
  bool _isClaiming = false;
  String? _claimError;

  List<Purifier>? get purifiers => _purifiers;
  bool get isClaiming => _isClaiming;
  String? get claimError => _claimError;

  Future<void> loadPurifiers({required String userId}) async {
    try {
      final purifiers = await purifierApi.fetchPurifiers(userId: userId);
      _update(purifiers: purifiers);
    } on ApiException catch (e) {
      developer.log('Purifiers fetch failed: ${e.message}', name: 'purifier');
      if (e.statusCode == 404) {
        _update(purifiers: []);
      } else {
        _update(purifiers: null);
      }
    }
  }

  /// Returns `true` if claiming succeeded, `false` otherwise.
  Future<bool> claimPurifier({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    _isClaiming = true;
    _claimError = null;
    notifyListeners();

    try {
      final purifier = await purifierApi.claimPurifier(
        userId: userId,
        data: data,
      );

      // Append to a new list instance so listeners detect the state change
      _purifiers = [...?_purifiers, purifier];
      _isClaiming = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      developer.log('Purifiers claim failed: ${e.message}', name: 'purifier');
      _claimError = e.message;
      _isClaiming = false;
      notifyListeners();
      return false;
    }
  }

  void clearClaimError() {
    if (_claimError != null) {
      _claimError = null;
      notifyListeners();
    }
  }

  void _update({List<Purifier>? purifiers}) {
    _purifiers = purifiers;
    notifyListeners();
  }
}
