import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/classification_record.dart';
import '../models/classification_result.dart';

/// Menyimpan dan membaca riwayat analisis di Firestore.
class FirestoreService {
  final _db = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _scans(String uid) =>
      _userDoc(uid).collection('scans');

  /// Simpan hasil + naikkan counter dalam satu batch (atomik).
  /// Sengaja TIDAK di-await: saat offline, commit baru selesai ketika
  /// koneksi kembali, jadi tidak boleh menahan UI.
  /// Mengembalikan id dokumen (null kalau belum login).
  String? saveScan({
    required String fileName,
    required String source,
    required int sizeBytes,
    required ClassificationResult result,
  }) {
    final uid = _uid;
    if (uid == null) return null;

    final ref = _scans(uid).doc(); // id dibuat lokal
    final batch = _db.batch();
    batch.set(ref, {
      'fileName': fileName,
      'source': source,
      'sizeBytes': sizeBytes,
      'ripeness': result.ripeness.name,
      'kategori': ClassificationRecord.kategoriText(result.ripeness),
      'confidence': result.confidence,
      'modelVersion': result.modelVersion,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _userDoc(uid),
      {
        'counts': {result.ripeness.name: FieldValue.increment(1)},
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    unawaited(batch.commit().catchError((e) {
      debugPrint('Gagal menyimpan riwayat: $e');
    }));
    return ref.id;
  }

  /// Riwayat terbaru (default 50), terbaru di atas.
Stream<List<ClassificationRecord>> watchHistory({int limit = 200}) {
    final uid = _uid;
    if (uid == null) return Stream.value(const []);
    return _scans(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs
        .map(ClassificationRecord.tryFromDoc)
        .whereType<ClassificationRecord>()
        .toList());
  }

  /// Jumlah hasil per kategori.
  Stream<Map<Ripeness, int>> watchCounts() {
    final uid = _uid;
    if (uid == null) {
      return Stream.value({for (final r in Ripeness.values) r: 0});
    }
    return _userDoc(uid).snapshots().map((s) {
      final c = (s.data()?['counts'] as Map<String, dynamic>?) ?? const {};
      return {
        for (final r in Ripeness.values) r: (c[r.name] as num?)?.toInt() ?? 0,
      };
    });
  }

  /// Isi label asli (kunci jawaban) untuk pengujian akurasi. null = hapus.
  Future<void> setLabelAsli(String scanId, Ripeness? label) async {
    final uid = _uid;
    if (uid == null) return;
    await _scans(uid).doc(scanId).update({
      'labelAsli': label?.name ?? FieldValue.delete(),
    });
  }
}