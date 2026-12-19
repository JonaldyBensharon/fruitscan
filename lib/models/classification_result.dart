/// URUTAN HARUS SAMA dengan output model (class_names.json):
/// 0 blackspotted, 1 cankered, 2 fresh, 3 green, 4 rotten.
enum Ripeness { blackspotted, cankered, fresh, green, rotten }

extension RipenessX on Ripeness {
  String get displayName => switch (this) {
    Ripeness.blackspotted => 'Bercak Hitam',
    Ripeness.cankered => 'Terinfeksi (Canker)',
    Ripeness.fresh => 'Matang (Segar)',
    Ripeness.green => 'Hijau (Belum Matang)',
    Ripeness.rotten => 'Busuk',
  };
}

/// Menerima 'fresh_orange', 'fresh', 'Fresh Orange', dst. Null kalau tidak dikenal.
Ripeness? ripenessFromLabel(String raw) {
  final n = raw
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\s-]+'), '_')
      .replaceAll('_orange', '');
  return Ripeness.values.asNameMap()[n];
}

class ClassificationResult {
  final Ripeness ripeness;
  final double confidence;
  final String? modelVersion;
  const ClassificationResult(this.ripeness, this.confidence,
      {this.modelVersion});

  /// Respons cloud: {"kategori": "fresh_orange", "confidence": 0.93, "modelVersion": "v1"}
  factory ClassificationResult.fromJson(Map<String, dynamic> j) {
    final raw = (j['kategori'] ?? j['label']) as String?;
    if (raw == null) {
      throw const FormatException('Response tidak memuat kategori');
    }
    final r = ripenessFromLabel(raw);
    if (r == null) throw FormatException('Kategori tidak dikenal: $raw');
    return ClassificationResult(
      r,
      (j['confidence'] as num).toDouble(),
      modelVersion: j['modelVersion'] as String?,
    );
  }
}