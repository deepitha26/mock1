class CharacterCompanion {
  const CharacterCompanion({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.speciesEn,
    required this.speciesTa,
    required this.colorHex,
    required this.accentHex,
    required this.favoriteInstrumentId,
    required this.greetingEn,
    required this.greetingTa,
    required this.soundAsset,
  });

  final String id;
  final String nameEn;
  final String nameTa;
  final String speciesEn;
  final String speciesTa;
  final String colorHex;
  final String accentHex;
  final String favoriteInstrumentId;
  final String greetingEn;
  final String greetingTa;
  final String soundAsset;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameTa': nameTa,
        'speciesEn': speciesEn,
        'speciesTa': speciesTa,
        'colorHex': colorHex,
        'accentHex': accentHex,
        'favoriteInstrumentId': favoriteInstrumentId,
        'greetingEn': greetingEn,
        'greetingTa': greetingTa,
        'soundAsset': soundAsset,
      };

  factory CharacterCompanion.fromJson(Map<String, dynamic> json) {
    return CharacterCompanion(
      id: json['id'] as String,
      nameEn: json['nameEn'] as String,
      nameTa: json['nameTa'] as String,
      speciesEn: json['speciesEn'] as String,
      speciesTa: json['speciesTa'] as String,
      colorHex: json['colorHex'] as String,
      accentHex: json['accentHex'] as String,
      favoriteInstrumentId: json['favoriteInstrumentId'] as String,
      greetingEn: json['greetingEn'] as String,
      greetingTa: json['greetingTa'] as String,
      soundAsset: json['soundAsset'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterCompanion &&
          other.id == id &&
          other.nameEn == nameEn &&
          other.nameTa == nameTa &&
          other.favoriteInstrumentId == favoriteInstrumentId &&
          other.soundAsset == soundAsset;

  @override
  int get hashCode => Object.hash(id, nameEn, nameTa, favoriteInstrumentId, soundAsset);
}
