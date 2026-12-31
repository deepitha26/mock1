import '../core/enums.dart';

class InstrumentNote {
  const InstrumentNote({
    required this.id,
    required this.label,
    required this.frequencyHz,
    required this.colorHex,
    required this.assetPath,
  });

  final String id;
  final String label;
  final double frequencyHz;
  final String colorHex;
  final String assetPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'frequencyHz': frequencyHz,
        'colorHex': colorHex,
        'assetPath': assetPath,
      };

  factory InstrumentNote.fromJson(Map<String, dynamic> json) {
    return InstrumentNote(
      id: json['id'] as String,
      label: json['label'] as String,
      frequencyHz: (json['frequencyHz'] as num).toDouble(),
      colorHex: json['colorHex'] as String,
      assetPath: json['assetPath'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstrumentNote &&
          other.id == id &&
          other.label == label &&
          other.frequencyHz == frequencyHz &&
          other.assetPath == assetPath;

  @override
  int get hashCode => Object.hash(id, label, frequencyHz, assetPath);
}

class Instrument {
  const Instrument({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.kind,
    required this.colorHex,
    required this.iconName,
    required this.notes,
  });

  final String id;
  final String nameEn;
  final String nameTa;
  final InstrumentKind kind;
  final String colorHex;
  final String iconName;
  final List<InstrumentNote> notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameTa': nameTa,
        'kind': kind.name,
        'colorHex': colorHex,
        'iconName': iconName,
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  factory Instrument.fromJson(Map<String, dynamic> json) {
    final rawNotes = (json['notes'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(InstrumentNote.fromJson)
        .toList();
    return Instrument(
      id: json['id'] as String,
      nameEn: json['nameEn'] as String,
      nameTa: json['nameTa'] as String,
      kind: InstrumentKind.fromString(json['kind'] as String?),
      colorHex: json['colorHex'] as String,
      iconName: json['iconName'] as String? ?? 'music_note',
      notes: rawNotes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Instrument &&
          other.id == id &&
          other.nameEn == nameEn &&
          other.kind == kind &&
          other.notes.length == notes.length;

  @override
  int get hashCode => Object.hash(id, nameEn, kind, notes.length);
}
