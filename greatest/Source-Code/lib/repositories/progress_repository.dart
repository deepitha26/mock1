import '../core/constants.dart';
import '../models/app_settings.dart';
import '../models/game_session.dart';
import '../models/rhyme_progress.dart';
import '../services/storage_service.dart';

class ProgressRepository {
  ProgressRepository(this._storage);
  final StorageService _storage;

  AppSettings loadSettings() {
    final map = _storage.readJsonMap(AppConstants.storageKeySettings);
    if (map == null) return const AppSettings();
    try {
      return AppSettings.fromJson(map);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _storage.writeJson(AppConstants.storageKeySettings, settings.toJson());
  }

  Map<String, RhymeProgress> loadProgress() {
    final map = _storage.readJsonMap(AppConstants.storageKeyProgress);
    if (map == null) return {};
    final out = <String, RhymeProgress>{};
    for (final entry in map.entries) {
      if (entry.value is Map<String, dynamic>) {
        try {
          out[entry.key] = RhymeProgress.fromJson(entry.value as Map<String, dynamic>);
        } catch (_) {}
      }
    }
    return out;
  }

  Future<void> saveProgress(Map<String, RhymeProgress> progress) async {
    final encoded = progress.map((key, value) => MapEntry(key, value.toJson()));
    await _storage.writeJson(AppConstants.storageKeyProgress, encoded);
  }

  List<GameSessionResult> loadSessions() {
    final list = _storage.readJsonList(AppConstants.storageKeySessions);
    if (list == null) return [];
    final out = <GameSessionResult>[];
    for (final item in list) {
      if (item is Map<String, dynamic>) {
        try {
          out.add(GameSessionResult.fromJson(item));
        } catch (_) {}
      }
    }
    return out;
  }

  Future<void> saveSessions(List<GameSessionResult> sessions) async {
    final trimmed = sessions.length > AppConstants.maxSavedSessions
        ? sessions.sublist(0, AppConstants.maxSavedSessions)
        : sessions;
    await _storage.writeJson(
      AppConstants.storageKeySessions,
      trimmed.map((s) => s.toJson()).toList(),
    );
  }

  Set<String> loadPlayedInstruments() {
    final list = _storage.readJsonList(AppConstants.storageKeyInstruments);
    if (list == null) return {};
    return list.map((e) => e.toString()).toSet();
  }

  Future<void> savePlayedInstruments(Set<String> ids) async {
    await _storage.writeJson(AppConstants.storageKeyInstruments, ids.toList()..sort());
  }

  Future<void> clearProgressOnly() async {
    await _storage.remove(AppConstants.storageKeyProgress);
    await _storage.remove(AppConstants.storageKeySessions);
    await _storage.remove(AppConstants.storageKeyInstruments);
  }
}
