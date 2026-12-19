import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:googleapis/drive/v3.dart' as gd;
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';

class DrivePickerScreen extends StatefulWidget {
  const DrivePickerScreen({super.key});
  @override
  State<DrivePickerScreen> createState() => _DrivePickerScreenState();
}

class _DrivePickerScreenState extends State<DrivePickerScreen> {
  late Future<List<gd.File>> _files;

  @override
  void initState() {
    super.initState();
    _files = context.read<ScanProvider>().drive.listImages();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pilih dari Google Drive'), backgroundColor: Colors.transparent),
        body: FutureBuilder<List<gd.File>>(
          future: _files,
          builder: (_, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.hasError) return Center(child: Text('Gagal memuat: ${s.error}'));
            final files = s.data!;
            if (files.isEmpty) return const Center(child: Text('Tidak ada gambar di Drive.'));
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10),
              itemCount: files.length,
              itemBuilder: (_, i) {
                final f = files[i];
                return GestureDetector(
                  onTap: () async {
                    await context.read<ScanProvider>().pickFromDrive(f.id!, f.name ?? 'drive.jpg');
                    if (context.mounted) context.pop();
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: f.thumbnailLink == null
                        ? const ColoredBox(color: Colors.black12, child: Icon(Icons.image))
                        : Image.network(f.thumbnailLink!, fit: BoxFit.cover),
                  ),
                );
              },
            );
          },
        ),
      );
}
