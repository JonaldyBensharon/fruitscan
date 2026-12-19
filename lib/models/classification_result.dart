enum Ripeness { belumMatang, setengahMatang, matang }

extension RipenessX on Ripeness {
  String get displayName => switch (this) {
    Ripeness.belumMatang => 'Belum Matang',
    Ripeness.setengahMatang => 'Setengah Matang',
    Ripeness.matang => 'Matang',
  };
}

class ClassificationResult {
  final Ripeness ripeness;
  final double confidence;
  final String? modelVersion;
  const ClassificationResult(this.ripeness, this.confidence,
      {this.modelVersion});

  /// Respons cloud: {"kategori": "Matang", "confidence": 0.93, "modelVersion": "v1"}
  /// Key lama "label" masih diterima.
  factory ClassificationResult.fromJson(Map<String, dynamic> j) {
    final raw = (j['kategori'] ?? j['label']) as String?;
    if (raw == null) {
      throw const FormatException('Response tidak memuat kategori');
    }
    final norm = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
    final r = switch (norm) {
      'belum_matang' || 'mentah' => Ripeness.belumMatang,
      'setengah_matang' => Ripeness.setengahMatang,
      'matang' => Ripeness.matang,
      _ => throw FormatException('Kategori tidak dikenal: $raw'),
    };
    return ClassificationResult(
      r,
      (j['confidence'] as num).toDouble(),
      modelVersion: j['modelVersion'] as String?,
    );
  }
}