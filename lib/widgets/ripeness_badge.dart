import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/classification_result.dart';

extension RipenessUi on Ripeness {
  String get label => displayName;

  Color get color => switch (this) {
        Ripeness.blackspotted => const Color(0xFF455A64),
        Ripeness.cankered => const Color(0xFFC62828),
        Ripeness.fresh => const Color(0xFFEF6C00),
        Ripeness.green => AppColors.leaf,
        Ripeness.rotten => const Color(0xFF6D4C41),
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
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      );
}