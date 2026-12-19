import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../core/api_exception.dart';
import '../models/classification_result.dart';

/// Menjalankan model MobileNetV2 (TFLite) langsung di HP.
class LocalClassifierService {
  static const _modelAsset = 'assets/models/mobilenetv2_orange_classifier.tflite';
  static const _size = 224;

  Interpreter? _interpreter;

  Future<Interpreter> _load() async =>
      _interpreter ??= await Interpreter.fromAsset(_modelAsset);

  Future<ClassificationResult> classify(Uint8List bytes) async {
    try {
      final interpreter = await _load();

      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw const ApiException('Gambar tidak dapat dibaca. Coba gambar lain.');
      }
      // Terapkan rotasi EXIF (foto kamera sering "miring"), lalu resize bilinear.
      final resized = img.copyResize(
        img.bakeOrientation(decoded),
        width: _size,
        height: _size,
        interpolation: img.Interpolation.linear,
      );

      // Preprocessing MobileNetV2: piksel -> rentang [-1, 1].
      final input = [
        List.generate(
          _size,
              (y) => List.generate(_size, (x) {
            final p = resized.getPixel(x, y);
            return [
              p.r / 127.5 - 1.0,
              p.g / 127.5 - 1.0,
              p.b / 127.5 - 1.0,
            ];
          }),
        ),
      ];
      final output = [List<double>.filled(Ripeness.values.length, 0.0)];

      interpreter.run(input, output);

      final probs = output[0];
      var best = 0;
      for (var i = 1; i < probs.length; i++) {
        if (probs[i] > probs[best]) best = i;
      }
      return ClassificationResult(
        Ripeness.values[best],
        probs[best],
        modelVersion: 'tflite-local',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Model lokal gagal dijalankan: $e');
    }
  }
}