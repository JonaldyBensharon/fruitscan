import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/classification_record.dart';
import '../models/classification_result.dart';
import '../services/firestore_service.dart';

/// Menyediakan riwayat, counter, dan statistik uji akurasi.
class HistoryProvider extends ChangeNotifier {
  final _store = FirestoreService();
  StreamSubscription? _histSub;
  StreamSubscription? _countSub;

  List<ClassificationRecord> records = const [];
  Map<Ripeness, int> counts = {for (final r in Ripeness.values) r: 0};
  bool loading = true;
  String? error;

  int get total => counts.values.fold(0, (a, b) => a + b);

  // --- Statistik uji akurasi (hanya data yang sudah diberi label asli) ---
  int get labeledCount => records.where((r) => r.labelAsli != null).length;
  int get correctCount =>
      records.where((r) => r.labelAsli != null && r.labelAsli == r.ripeness).length;
  double? get accuracy => labeledCount == 0 ? null : correctCount / labeledCount;

  HistoryProvider() {
    _histSub = _store.watchHistory().listen((list) {
      records = list;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (e) {
      error = 'Gagal memuat riwayat: $e';
      loading = false;
      notifyListeners();
    });
    _countSub = _store.watchCounts().listen((c) {
      counts = c;
      notifyListeners();
    }, onError: (e) => debugPrint('Gagal memuat counter: $e'));
  }

  /// Isi/hapus label asli. Mengembalikan false kalau gagal.
  Future<bool> setLabelAsli(String scanId, Ripeness? label) async {
    try {
      await _store.setLabelAsli(scanId, label);
      return true;
    } catch (e) {
      debugPrint('Gagal menyimpan label asli: $e');
      return false;
    }
  }

  String _q(String s) => '"${s.replaceAll('"', '""')}"';

  /// CSV untuk analisis di Sheets/Excel (urut dari yang terlama).
  String toCsv() {
    final b = StringBuffer(
        'waktu,file,sumber,prediksi,confidence,label_asli,benar,model\n');
    for (final r in records.reversed) {
      final asli = r.labelAsli;
      b.writeln([
        r.createdAt.toIso8601String(),
        _q(r.fileName),
        r.source,
        _q(ClassificationRecord.kategoriText(r.ripeness)),
        r.confidence.toStringAsFixed(4),
        asli == null ? '' : _q(ClassificationRecord.kategoriText(asli)),
        asli == null ? '' : (asli == r.ripeness ? '1' : '0'),
        r.modelVersion ?? '',
      ].join(','));
    }
    return b.toString();
  }

  @override
  void dispose() {
    _histSub?.cancel();
    _countSub?.cancel();
    super.dispose();
  }
}