import 'package:cloud_firestore/cloud_firestore.dart';
import 'classification_result.dart';

/// Satu baris riwayat analisis yang tersimpan di Firestore.
class ClassificationRecord {
  final String id;
  final String fileName;
  final Ripeness ripeness;
  final double confidence;
  final String source; // 'device' | 'drive'
  final String? modelVersion;
  final Ripeness? labelAsli; // diisi manual saat pengujian akurasi
  final DateTime createdAt;

  const ClassificationRecord({
    required this.id,
    required this.fileName,
    required this.ripeness,
    required this.confidence,
    required this.source,
    required this.createdAt,
    this.modelVersion,
    this.labelAsli,
  });

  static String kategoriText(Ripeness r) => switch (r) {
    Ripeness.belumMatang => 'Belum Matang',
    Ripeness.setengahMatang => 'Setengah Matang',
    Ripeness.matang => 'Matang',
  };

  /// Kembali null kalau dokumennya rusak/tidak lengkap.
  static ClassificationRecord? tryFromDoc(
      DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    if (m == null) return null;
    final r = Ripeness.values.asNameMap()[m['ripeness'] as String?];
    if (r == null) return null;
    return ClassificationRecord(
      id: d.id,
      fileName: (m['fileName'] as String?) ?? '-',
      ripeness: r,
      confidence: (m['confidence'] as num?)?.toDouble() ?? 0,
      source: (m['source'] as String?) ?? 'device',
      modelVersion: m['modelVersion'] as String?,
      labelAsli: Ripeness.values.asNameMap()[m['labelAsli'] as String?],
      // createdAt masih null sebentar sebelum server mengisi timestamp
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}