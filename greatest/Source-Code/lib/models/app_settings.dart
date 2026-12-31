import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.defaultFilter = LanguageFilter.all,
    this.showTransliteration = true,
    this.soundEnabled = true,
    this.volume = 0.85,
    this.reducedMotion = false,
    this.selectedCharacterId = 'kavi',
    this.playbackSpeed = 1.0,
  });

  final AppThemePreference themePreference;
  final LanguageFilter defaultFilter;
  final bool showTransliteration;
  final bool soundEnabled;
  final double volume;
  final bool reducedMotion;
  final String selectedCharacterId;
  final double playbackSpeed;

  ThemeMode get themeMode => switch (themePreference) {
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
        AppThemePreference.system => ThemeMode.system,
      };

  AppSettings copyWith({
    AppThemePreference? themePreference,
    LanguageFilter? defaultFilter,
    bool? showTransliteration,
    bool? soundEnabled,
    double? volume,
    bool? reducedMotion,
    String? selectedCharacterId,
    double? playbackSpeed,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      defaultFilter: defaultFilter ?? this.defaultFilter,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
      reducedMotion: reducedMotion ?? this.reducedMotion,
      selectedCharacterId: selectedCharacterId ?? this.selectedCharacterId,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
    );
  }

  Map<String, dynamic> toJson() => {
        'themePreference': themePreference.name,
        'defaultFilter': defaultFilter.name,
        'showTransliteration': showTransliteration,
        'soundEnabled': soundEnabled,
        'volume': volume,
        'reducedMotion': reducedMotion,
        'selectedCharacterId': selectedCharacterId,
        'playbackSpeed': playbackSpeed,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawSpeed = (json['playbackSpeed'] as num?)?.toDouble() ?? 1.0;
    final allowedSpeed = [0.75, 1.0, 1.25].contains(rawSpeed) ? rawSpeed : 1.0;
    return AppSettings(
      themePreference: AppThemePreference.fromString(json['themePreference'] as String?),
      defaultFilter: LanguageFilter.fromString(json['defaultFilter'] as String?),
      showTransliteration: json['showTransliteration'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      volume: ((json['volume'] as num?)?.toDouble() ?? 0.85).clamp(0.0, 1.0),
      reducedMotion: json['reducedMotion'] as bool? ?? false,
      selectedCharacterId: json['selectedCharacterId'] as String? ?? 'kavi',
      playbackSpeed: allowedSpeed,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppSettings &&
            other.themePreference == themePreference &&
            other.defaultFilter == defaultFilter &&
            other.showTransliteration == showTransliteration &&
            other.soundEnabled == soundEnabled &&
            other.volume == volume &&
            other.reducedMotion == reducedMotion &&
            other.selectedCharacterId == selectedCharacterId &&
            other.playbackSpeed == playbackSpeed;
  }

  @override
  int get hashCode => Object.hash(
        themePreference,
        defaultFilter,
        showTransliteration,
        soundEnabled,
        volume,
        reducedMotion,
        selectedCharacterId,
        playbackSpeed,
      );
}
