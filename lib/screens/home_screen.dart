import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/scan_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScanProvider>();
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 35, 24, 25),
            decoration: const BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(56), bottomRight: Radius.circular(12)),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bagaimana kondisi buahmu?',
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700, height: 1.15)),
              SizedBox(height: 8),
              Text('Ambil foto atau pilih dari Drive. Jika koneksi internet memadai, klasifikasi akan menggunakan'
              ' model di Cloud. Jika koneksi internet terputus, klasifikasi akan menggunakan model lokal.',
                  style: TextStyle(color: AppColors.lime, fontSize: 13)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              // Preview
              AspectRatio(
                aspectRatio: 1.2,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: AppColors.leaf.withOpacity(.2), width: 2),
                  ),
                  child: p.imageBytes == null
                      ? const Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.eco_outlined, size: 56, color: AppColors.leaf),
                        SizedBox(height: 8),
                        Text('Belum ada gambar'),
                      ]))
                      : Image.memory(p.imageBytes!, fit: BoxFit.cover, width: double.infinity),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                _SourceButton(Icons.photo_library_outlined, 'Galeri',
                        () => p.pickFromDevice(ImageSource.gallery)),
                const SizedBox(width: 10),
                _SourceButton(Icons.photo_camera_outlined, 'Kamera',
                        () => p.pickFromDevice(ImageSource.camera)),
                const SizedBox(width: 10),
                _SourceButton(Icons.cloud_outlined, 'Drive', () => context.push('/drive')),
              ]),
              const SizedBox(height: 24),
              if (p.status == ScanStatus.error)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(p.error ?? 'Terjadi kesalahan',
                      style: const TextStyle(color: Colors.redAccent)),
                ),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.citrus,
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(28), bottomRight: Radius.circular(28),
                            topRight: Radius.circular(8), bottomLeft: Radius.circular(8))),
                  ),
                  onPressed: p.imageBytes == null || p.status == ScanStatus.loading
                      ? null
                      : () async {
                    if (await p.analyze() && context.mounted) context.push('/result');
                  },
                  child: p.status == ScanStatus.loading
                      ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Periksa Kondisi',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => context.push('/history'),
                icon: const Icon(Icons.history),
                label: const Text('Lihat riwayat'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SourceButton(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
            color: AppColors.lime.withOpacity(.55), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Icon(icon, color: AppColors.forest),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  );
}