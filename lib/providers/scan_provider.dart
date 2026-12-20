import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/classification_result.dart';
import '../services/classifier_service.dart';
import '../services/firestore_service.dart';

enum ScanStatus { idle, loading, done, error }

class ScanProvider extends ChangeNotifier {
  final _classifier = ClassifierService();
  final _store = FirestoreService();
  final _picker = ImagePicker();

  Uint8List? imageBytes;
  String fileName = 'fruit.jpg';
  // Dipertahankan agar struktur data riwayat di Firestore tidak berubah.
  final String source = 'device';
  ScanStatus status = ScanStatus.idle;
  ClassificationResult? result;
  String? lastScanId; // id dokumen riwayat dari analisis terakhir
  String? error;

  String _msg(Object e) =>
      e is ApiException ? e.message : 'Terjadi kesalahan: $e';

  Future<void> pickFromDevice(ImageSource src) async {
    final f = await _picker.pickImage(source: src, maxWidth: 1024);
    if (f == null) return;
    setImage(await f.readAsBytes(), f.name);
  }

  void setImage(Uint8List bytes, String name) {
    imageBytes = bytes;
    fileName = name;
    result = null;
    lastScanId = null;
    status = ScanStatus.idle;
    notifyListeners();
  }

  Future<bool> analyze() async {
    if (imageBytes == null) return false;
    status = ScanStatus.loading;
    notifyListeners();
    try {
      final r = await _classifier.classify(imageBytes!, fileName);
      result = r;
      lastScanId = _store.saveScan(
        fileName: fileName,
        source: source,
        sizeBytes: imageBytes!.length,
        result: r,
      );
      status = ScanStatus.done;
      notifyListeners();
      return true;
    } catch (e) {
      error = _msg(e);
      status = ScanStatus.error;
      notifyListeners();
      return false;
    }
  }

  /// Untuk pengujian akurasi: isi label asli pada hasil terakhir.
  Future<void> setLabelAsli(Ripeness? label) async {
    final id = lastScanId;
    if (id == null) return;
    await _store.setLabelAsli(id, label);
  }

  void reset() {
    imageBytes = null;
    result = null;
    lastScanId = null;
    status = ScanStatus.idle;
    notifyListeners();
  }
}