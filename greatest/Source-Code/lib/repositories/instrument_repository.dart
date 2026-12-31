import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../models/instrument.dart';

class InstrumentRepository {
  InstrumentRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<Instrument>? _cache;

  Future<List<Instrument>> loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await _bundle.loadString(AppConstants.instrumentsAsset);
    final list = (jsonDecode(raw) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Instrument.fromJson)
        .toList();
    _cache = List.unmodifiable(list);
    return _cache!;
  }
}
