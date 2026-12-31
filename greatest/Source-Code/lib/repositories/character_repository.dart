import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../models/character_companion.dart';

class CharacterRepository {
  CharacterRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<CharacterCompanion>? _cache;

  Future<List<CharacterCompanion>> loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await _bundle.loadString(AppConstants.charactersAsset);
    final list = (jsonDecode(raw) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(CharacterCompanion.fromJson)
        .toList();
    _cache = List.unmodifiable(list);
    return _cache!;
  }
}
