import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/classification_result.dart';

extension RipenessUi on Ripeness {
  String get label => switch (this) {
        Ripeness.belumMatang => 'Belum matang',
        Ripeness.setengahMatang => 'Setengah matang',
        Ripeness.matang => 'Matang',
      };
  Color get color => switch (this) {
        Ripeness.belumMatang => AppColors.leaf,
        Ripeness.setengahMatang => const Color(0xFFE0A800),
        Ripeness.matang => AppColors.citrus,
      };
  String get tip => switch (this) {
        Ripeness.belumMatang => 'Simpan dulu beberapa hari sebelum dimakan.',
        Ripeness.setengahMatang => 'Hampir siap, tunggu 1–2 hari lagi.',
        Ripeness.matang => 'Siap dimakan sekarang.',
      };
}

class RipenessBadge extends StatelessWidget {
  final Ripeness ripeness;
  const RipenessBadge(this.ripeness, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: ripeness.color,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22), bottomRight: Radius.circular(22),
              topRight: Radius.circular(6), bottomLeft: Radius.circular(6)),
        ),
        child: Text(ripeness.label,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
      );
}
