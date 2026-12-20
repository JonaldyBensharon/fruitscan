import 'package:flutter/material.dart';
import '../core/ripeness_ui.dart';
import '../models/classification_result.dart';

class RipenessBadge extends StatelessWidget {
  final Ripeness ripeness;
  const RipenessBadge(this.ripeness, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: ripeness.uiColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(6),
          ),
        ),
        child: Text(
          ripeness.displayName,
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      );
}