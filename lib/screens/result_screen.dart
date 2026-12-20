import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/ripeness_ui.dart';
import '../core/theme.dart';
import '../models/classification_result.dart';
import '../providers/scan_provider.dart';
import '../widgets/ripeness_badge.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScanProvider>();
    final r = p.result;
    if (r == null || p.imageBytes == null) {
      return const Scaffold(body: Center(child: Text('Belum ada hasil')));
    }
    final processedAt = r.source == InferenceSource.cloud
        ? 'Cloud'
        : 'Perangkat (model lokal)';
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(56),
                bottomRight: Radius.circular(12)),
            child: Stack(children: [
              Image.memory(p.imageBytes!,
                  height: 340, width: double.infinity, fit: BoxFit.cover),
              Positioned(
                top: 52,
                left: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: AppColors.forest),
                      onPressed: () => context.pop()),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Hasil klasifikasi',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 8),
              RipenessBadge(r.ripeness),
              const SizedBox(height: 14),
              Text(r.ripeness.description,
                  style: const TextStyle(fontSize: 16, height: 1.4)),
              const SizedBox(height: 20),
              Text('Tingkat keyakinan ${(r.confidence * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: r.confidence.clamp(0.0, 1.0),
                  minHeight: 12,
                  color: r.ripeness.uiColor,
                  backgroundColor: AppColors.lime.withOpacity(.4),
                ),
              ),
              const SizedBox(height: 16),
              Text(r.ripeness.advice, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 14),
              const Text(
                'Hasil yang diberikan merupakan estimasi. Pastikan gambar yang '
                'dianalisis adalah buah jeruk. Jika objek lain diberikan, model '
                'tetap akan memilih salah satu dari lima kategori: Berbercak Hitam, '
                'Terinfeksi Penyakit, Matang dengan Kualitas Baik, Berkulit Hijau, '
                'atau Busuk.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Text(
                'Diproses di: $processedAt'
                '${r.modelVersion != null ? ' • Model: ${r.modelVersion}' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () {
                    p.reset();
                    context.go('/');
                  },
                  child: const Text('Scan buah lain'),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}