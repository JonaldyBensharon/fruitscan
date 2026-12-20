import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import '../core/api_exception.dart';
import '../core/config.dart';
import '../models/classification_result.dart';

// Mengirim gambar ke model di Cloud dan membaca hasilnya
class CloudApiService {
  Future<ClassificationResult> classify(
      Uint8List bytes, String filename) async {
    try {
      final res = await _post(bytes, filename).timeout(Config.cloudTimeout);
      if (res.statusCode != 200) {
        throw ApiException(
          _errorMessage(res),
          unreachable: res.statusCode >= 500,
        );
      }
      return ClassificationResult.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>);
    } on TimeoutException {
      throw ApiException(
        'Waktu tunggu habis (${Config.cloudTimeout.inSeconds} detik).',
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

  Future<http.Response> _post(Uint8List bytes, String filename) async {
    final req = http.MultipartRequest(
        'POST', Uri.parse('${Config.baseUrl}${Config.predictPath}'))
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: _mediaType(filename),
      ));
    return http.Response.fromStream(await req.send());
  }

  MediaType _mediaType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return MediaType('image', ext == 'png' ? 'png' : 'jpeg');
  }

  // Backend mengirim {"error":{"code":"...","message":"..."}}.
  String _errorMessage(http.Response res) {
    try {
      final j = jsonDecode(res.body);
      final e = j is Map ? j['error'] : null;
      if (e is Map && e['message'] is String) return e['message'] as String;
    } catch (_) {}
    return 'Server cloud menjawab ${res.statusCode}. Coba lagi nanti.';
  }
}