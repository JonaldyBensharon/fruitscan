import 'dart:typed_data';
import '../core/api_exception.dart';
import '../core/config.dart';
import '../models/classification_result.dart';
import 'cloud_api_service.dart';
import 'local_classifier_service.dart';

export '../core/api_exception.dart';

// Pintu tunggal klasifikasi: validasi gambar, lalu pilih Cloud atau lokal
class ClassifierService {
  final _cloud = CloudApiService();
  final _local = LocalClassifierService();

  Future<ClassificationResult> classify(
      Uint8List bytes, String filename) async {
    _validate(bytes, filename);
    switch (Config.mode) {
      case ClassifierMode.local:
        return _local.classify(bytes);
      case ClassifierMode.cloud:
        return _cloud.classify(bytes, filename);
      case ClassifierMode.auto:
        try {
          return await _cloud.classify(bytes, filename);
        } on ApiException catch (e) {
          // Offline, timeout, cold start, atau 5xx, gunakan model di perangkat
          if (e.unreachable) return _local.classify(bytes);
          rethrow;
        }
    }
  }

  void _validate(Uint8List bytes, String filename) {
    if (bytes.isEmpty) {
      throw const ApiException('File gambar kosong.');
    }
    if (bytes.length > Config.maxImageBytes) {
      throw const ApiException('Ukuran gambar melebihi 10 MB.');
    }
    final ext = filename.split('.').last.toLowerCase();
    if (!Config.allowedExtensions.contains(ext)) {
      throw const ApiException('Format gambar harus JPG atau PNG.');
    }
  }
}