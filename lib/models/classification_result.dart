// Lima kelas keluaran model.
// URUTAN enum = urutan indeks output model (0..4) pada class_names.json:
// 0 blackspotted_orange
// 1 cankered_orange
// 2 fresh_orange,
// 3 green_orange
// 4 rotten_orange.
enum Ripeness { blackspotted, cankered, fresh, green, rotten }

extension RipenessX on Ripeness {
  // Label asli dari model/backend.
  String get modelLabel => switch (this) {
        Ripeness.blackspotted => 'blackspotted_orange',
        Ripeness.cankered => 'cankered_orange',
        Ripeness.fresh => 'fresh_orange',
        Ripeness.green => 'green_orange',
        Ripeness.rotten => 'rotten_orange',
      };

  // Nama kategori yang tampil di aplikasi.
  String get displayName => switch (this) {
        Ripeness.blackspotted => 'Berbercak Hitam',
        Ripeness.cankered => 'Terinfeksi Penyakit',
        Ripeness.fresh => 'Matang dengan Kualitas Baik',
        Ripeness.green => 'Berkulit Hijau',
        Ripeness.rotten => 'Busuk',
      };

  // Keterangan ringkas makna kategori.
  String get description => switch (this) {
        Ripeness.blackspotted =>
          'Jeruk memiliki bercak-bercak hitam pada bagian kulitnya yang '
              'menunjukkan adanya kerusakan atau perubahan kondisi permukaan buah.',
        Ripeness.cankered =>
          'Jeruk menunjukkan gejala penyakit berupa kerusakan atau bercak '
              'pada kulit buah yang dapat memengaruhi kualitasnya.',
        Ripeness.fresh =>
          'Jeruk memiliki kondisi relatif baik dengan kulit yang tampak segar '
              'dan tidak menunjukkan kerusakan atau bercak yang berarti.',
        Ripeness.green =>
          'Jeruk memiliki warna kulit yang dominan hijau. Warna tersebut '
              'merupakan karakteristik visual buah dan tidak secara langsung '
              'menunjukkan bahwa jeruk belum matang.',
        Ripeness.rotten =>
          'Jeruk menunjukkan kondisi pembusukan atau kerusakan berat yang '
              'menandakan kualitas buah sudah menurun secara signifikan.',
      };
}

// Mengubah label model/backend menjadi enum. null jika tidak dikenal.
// Menerima 'rotten_orange', 'rotten', 'Rotten Orange', 'black-spotted', dll.
Ripeness? ripenessFromModelLabel(String raw) {
  var norm = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
  if (norm.endsWith('_orange')) {
    norm = norm.substring(0, norm.length - '_orange'.length);
  }
  return switch (norm) {
    'blackspotted' || 'black_spotted' => Ripeness.blackspotted,
    'cankered' || 'canker' || 'canker_affected' => Ripeness.cankered,
    'fresh' => Ripeness.fresh,
    'green' => Ripeness.green,
    'rotten' => Ripeness.rotten,
    _ => null,
  };
}

class ClassificationResult {
  final Ripeness ripeness;
  final double confidence;
  final String? modelVersion;
  const ClassificationResult(this.ripeness, this.confidence,
      {this.modelVersion});

  /// Respons cloud:
  /// {"kategori": "rotten_orange", "confidence": 0.97, "modelVersion": "v1"}
  factory ClassificationResult.fromJson(Map<String, dynamic> j) {
    final raw = (j['kategori'] ?? j['label']) as String?;
    if (raw == null) {
      throw const FormatException('Response tidak memuat kategori');
    }
    final r = ripenessFromModelLabel(raw) ??
        (throw FormatException('Kategori tidak dikenal: $raw'));
    return ClassificationResult(
      r,
      (j['confidence'] as num).toDouble(),
      modelVersion: j['modelVersion'] as String?,
    );
  }
}