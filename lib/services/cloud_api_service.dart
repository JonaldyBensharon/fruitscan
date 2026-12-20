import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import '../core/config.dart';
import '../models/classification_result.dart';

/// Error dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

// Mengirim gambar ke model di cloud, menerima kategori hasil klasifikasi.
class CloudApiService {
  Future<ClassificationResult> classify(
      Uint8List bytes, String filename) async {
    _validate(bytes, filename);
    if (Config.useMock) return _mock();

    try {
      final req = http.MultipartRequest(
          'POST', Uri.parse('${Config.baseUrl}${Config.predictPath}'))
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
          contentType: _mediaType(filename),
        ));
      final streamed = await req.send().timeout(Config.apiTimeout);
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode != 200) {
        throw ApiException(_errorMessage(res));
      }
      return ClassificationResult.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>);
    } on TimeoutException {
      throw ApiException(
          'Waktu tunggu habis (${Config.apiTimeout.inSeconds} detik). Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
          'Tidak ada koneksi internet atau server tidak terjangkau.');
    } on FormatException catch (e) {
      throw ApiException('Response server tidak valid: ${e.message}');
    } on TypeError {
      throw const ApiException('Format response server tidak sesuai.');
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

  MediaType _mediaType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return MediaType('image', ext == 'png' ? 'png' : 'jpeg');
  }

  /// Backend mengirim {"error":{"code":"...","message":"..."}}.
  String _errorMessage(http.Response res) {
    try {
      final j = jsonDecode(res.body);
      final e = j is Map ? j['error'] : null;
      if (e is Map && e['message'] is String) return e['message'] as String;
    } catch (_) {}
    return 'Server cloud menjawab ${res.statusCode}. Coba lagi nanti.';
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