import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import '../models/rhyme_song.dart';

class RhymeRepository {
  RhymeRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<RhymeSong>? _cache;

  Future<List<RhymeSong>> loadAll() async {
    if (_cache != null) return _cache!;
    final enRaw = await _bundle.loadString(AppConstants.rhymesEnAsset);
    final taRaw = await _bundle.loadString(AppConstants.rhymesTaAsset);
    final enList = (jsonDecode(enRaw) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(RhymeSong.fromJson);
    final taList = (jsonDecode(taRaw) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(RhymeSong.fromJson);
    _cache = List.unmodifiable([...enList, ...taList]);
    return _cache!;
  }

  Future<List<RhymeSong>> loadByLanguage(RhymeLanguage language) async {
    final all = await loadAll();
    return all.where((s) => s.language == language).toList(growable: false);
  }
}
