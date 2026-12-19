import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../core/api_exception.dart';
import '../core/config.dart';
import '../models/classification_result.dart';
import 'local_classifier_service.dart';

export '../core/api_exception.dart';

/// Mengklasifikasi gambar: model lokal, API cloud, atau tiruan (lihat Config.mode).
class CloudApiService {
  final _local = LocalClassifierService();

  Future<ClassificationResult> classify(
      Uint8List bytes, String filename) async {
    _validate(bytes, filename);
    switch (Config.mode) {
      case ClassifierMode.mock:
        return _mock();
      case ClassifierMode.local:
        return _local.classify(bytes);
      case ClassifierMode.cloud:
        try {
          return await _cloud(bytes, filename);
        } on ApiException catch (e) {
          if (Config.fallbackToLocal && e.unreachable) {
            return _local.classify(bytes);
          }
          rethrow;
        }
    }
  }

  Future<ClassificationResult> _cloud(Uint8List bytes, String filename) async {
    try {
      final req = http.MultipartRequest(
          'POST', Uri.parse('${Config.baseUrl}${Config.predictPath}'))
        ..files.add(
            http.MultipartFile.fromBytes('image', bytes, filename: filename));
      final streamed = await req.send().timeout(Config.apiTimeout);
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode != 200) {
        throw ApiException(
          'Server cloud menjawab ${res.statusCode}. Coba lagi nanti.',
          unreachable: res.statusCode >= 500,
        );
      }
      return ClassificationResult.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>);
    } on TimeoutException {
      throw ApiException(
        'Waktu tunggu habis (${Config.apiTimeout.inSeconds} detik). Coba lagi.',
        unreachable: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak ada koneksi internet atau server tidak terjangkau.',
        unreachable: true,
      );
    } on FormatException catch (e) {
      throw ApiException('Response server tidak valid: ${e.message}');
    } on TypeError {
      throw const ApiException('Format response server tidak sesuai.');
    }
  }

  void _validate(Uint8List bytes, String filename) {
    if (bytes.length > Config.maxImageBytes) {
      throw const ApiException('Ukuran gambar melebihi 10 MB.');
    }
    final ext = filename.split('.').last.toLowerCase();
    if (!Config.allowedExtensions.contains(ext)) {
      throw const ApiException('Format gambar harus JPG atau PNG.');
    }
  }

  Future<ClassificationResult> _mock() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final r = Random();
    return ClassificationResult(
      Ripeness.values[r.nextInt(Ripeness.values.length)],
      0.75 + r.nextDouble() * 0.24,
      modelVersion: 'mock',
    );
  }
}