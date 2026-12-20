import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../core/api_exception.dart';
import '../models/classification_result.dart';

const _size = 224;

// Menjalankan model MobileNetV2 (TFLite) langsung di perangkat
class LocalClassifierService {
  static const _modelAsset =
      'assets/models/mobilenetv2_orange_classifier.tflite';
  static const _labelsAsset = 'assets/models/class_names.json';

  Interpreter? _interpreter;
  List<Ripeness>? _classes;

  Future<ClassificationResult> classify(Uint8List bytes) async {
    try {
      // Decode + resize + normalisasi berat, jalankan di isolate terpisah.
      final input = await compute(_preprocess, bytes);
      if (input == null) {
        throw const ApiException('Gambar tidak dapat dibaca. Coba gambar lain.');
      }

      await _ensureLoaded();
      final classes = _classes!;
      final output = [List<double>.filled(classes.length, 0.0)];

      // Input float32 [1,224,224,3] dikirim sebagai byte mentah
      _interpreter!.run(input.buffer.asUint8List(), output);

      final probs = output[0];
      var best = 0;
      for (var i = 1; i < probs.length; i++) {
        if (probs[i] > probs[best]) best = i;
      }
      return ClassificationResult(
        classes[best],
        probs[best],
        modelVersion: 'tflite-local',
        source: InferenceSource.local,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Model lokal gagal dijalankan: $e');
    }
  }

  Future<void> _ensureLoaded() async {
    if (_interpreter != null && _classes != null) return;
    final interpreter = await Interpreter.fromAsset(_modelAsset);
    final classes = await _loadClasses();
    final outCount = interpreter.getOutputTensor(0).shape.last;
    if (outCount != classes.length) {
      interpreter.close();
      throw ApiException(
          'Jumlah output model ($outCount) tidak sama dengan class_names.json (${classes.length}).');
    }
    _interpreter = interpreter;
    _classes = classes;
  }

  // Urutan list di class_names.json = urutan indeks output model
  Future<List<Ripeness>> _loadClasses() async {
    final raw = jsonDecode(await rootBundle.loadString(_labelsAsset)) as List;
    return raw.map((e) {
      final r = ripenessFromModelLabel(e as String);
      if (r == null) throw ApiException('Label model tidak dikenal: $e');
      return r;
    }).toList();
  }
}

// Preprocessing MobileNetV2
Float32List? _preprocess(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  // Terapkan rotasi EXIF, paksa 8-bit RGB (tanpa alpha/grayscale / 16-bit)
  final rgb = img
      .bakeOrientation(decoded)
      .convert(format: img.Format.uint8, numChannels: 3);
  final resized = img.copyResize(
    rgb,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.linear,
  );

  final out = Float32List(_size * _size * 3);
  var i = 0;
  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final p = resized.getPixel(x, y);
      out[i++] = p.r / 127.5 - 1.0;
      out[i++] = p.g / 127.5 - 1.0;
      out[i++] = p.b / 127.5 - 1.0;
    }
  }
  return out;
}