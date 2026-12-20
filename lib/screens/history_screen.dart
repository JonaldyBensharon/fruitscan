import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/ripeness_ui.dart';
import '../core/theme.dart';
import '../models/classification_record.dart';
import '../models/classification_result.dart';
import '../providers/history_provider.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _fmt(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';

Future<void> _export(BuildContext context, HistoryProvider h) async {
  await Clipboard.setData(ClipboardData(text: h.toCsv()));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content:
        Text('CSV (${h.records.length} baris) disalin. Tempel di Sheets/Excel.'),
  ));
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HistoryProvider>();
    final acc = h.accuracy;
    return Scaffold(
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 56, 8, 24),
          decoration: const BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(56),
                bottomRight: Radius.circular(12)),
          ),
          child: Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            const SizedBox(width: 4),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Riwayat',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700)),
              Text('${h.total} buah dianalisis',
                  style: const TextStyle(color: AppColors.lime, fontSize: 14)),
            ]),
            const Spacer(),
            IconButton(
              tooltip: 'Salin CSV',
              icon: const Icon(Icons.ios_share, color: Colors.white),
              onPressed: h.records.isEmpty ? null : () => _export(context, h),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: LayoutBuilder(builder: (context, c) {
            const gap = 10.0;
            final w = ((c.maxWidth - gap * 2) / 3).floorToDouble();
            return Wrap(spacing: gap, runSpacing: gap, children: [
              for (final r in Ripeness.values)
                SizedBox(
                  width: w,
                  height: 92,
                  child: _CountCard(
                    label: ClassificationRecord.kategoriText(r),
                    count: h.counts[r] ?? 0,
                    color: r.uiColor,
                  ),
                ),
            ]);
          }),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
          child: Text(
            acc == null
                ? 'Ketuk item riwayat untuk mengisi label asli (uji akurasi).'
                : 'Akurasi uji: ${h.correctCount}/${h.labeledCount} benar '
                    '(${(acc * 100).toStringAsFixed(1)}%)',
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
        Expanded(child: _Body(h)),
      ]),
    );
  }
}

class _Body extends StatelessWidget {
  final HistoryProvider h;
  const _Body(this.h);

  @override
  Widget build(BuildContext context) {
    if (h.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (h.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(h.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent)),
        ),
      );
    }
    if (h.records.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.history, size: 56, color: AppColors.leaf),
          SizedBox(height: 8),
          Text('Belum ada riwayat'),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      itemCount: h.records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _RecordTile(h.records[i]),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _CountCard(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$count',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      );
}

class _RecordTile extends StatelessWidget {
  final ClassificationRecord r;
  const _RecordTile(this.r);

  void _pickLabel(BuildContext context) {
    final h = context.read<HistoryProvider>();
    final messenger = ScaffoldMessenger.of(context);

    Future<void> save(BuildContext sheetCtx, Ripeness? label) async {
      Navigator.pop(sheetCtx);
      final ok = await h.setLabelAsli(r.id, label);
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Gagal menyimpan label asli.')));
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Label asli buah ini',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            for (final x in Ripeness.values)
              ListTile(
                title: Text(ClassificationRecord.kategoriText(x)),
                trailing:
                    r.labelAsli == x ? const Icon(Icons.check_circle) : null,
                onTap: () => save(ctx, x),
              ),
            if (r.labelAsli != null)
              ListTile(
                title: const Text('Hapus label'),
                leading: const Icon(Icons.delete_outline),
                onTap: () => save(ctx, null),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = r.ripeness.uiColor;
    final asli = r.labelAsli;
    return GestureDetector(
      onTap: () => _pickLabel(context),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.leaf.withOpacity(.15)),
        ),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: c.withOpacity(.15),
            child: Icon(Icons.eco_outlined, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ClassificationRecord.kategoriText(r.ripeness),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(r.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 2),
              Row(children: [
                Icon(
                    r.source == 'drive'
                        ? Icons.cloud_outlined
                        : Icons.phone_android,
                    size: 13,
                    color: Colors.black45),
                const SizedBox(width: 4),
                Text(_fmt(r.createdAt),
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black45)),
              ]),
              if (asli != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Icon(asli == r.ripeness ? Icons.check_circle : Icons.cancel,
                      size: 14,
                      color: asli == r.ripeness
                          ? const Color(0xFF2E7D32)
                          : Colors.redAccent),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                        'Asli: ${ClassificationRecord.kategoriText(asli)}',
                        style: const TextStyle(fontSize: 12)),
                  ),
                ]),
              ],
            ]),
          ),
          Text('${(r.confidence * 100).toStringAsFixed(1)}%',
              style: TextStyle(fontWeight: FontWeight.w700, color: c)),
        ]),
      ),
    );
  }
}