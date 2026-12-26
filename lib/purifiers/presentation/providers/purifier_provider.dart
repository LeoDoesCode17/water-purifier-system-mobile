// lib/purifiers/presentation/providers/purifier_provider.dart

import 'package:flutter/widgets.dart';
import 'package:water_purifier_system_v2/core/exceptions/api_exception.dart';
import 'package:water_purifier_system_v2/purifiers/data/api/purifier_api.dart';
import 'package:water_purifier_system_v2/purifiers/data/models/purifier_model.dart';

import 'dart:developer' as developer;

class PurifierProvider extends ChangeNotifier {
  final PurifierApi purifierApi;

  PurifierProvider({required this.purifierApi});

  List<Purifier>? _purifiers;

  List<Purifier>? get purifiers => _purifiers;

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

  void _update({List<Purifier>? purifiers}) {
    _purifiers = purifiers;
    notifyListeners();
  }
}
