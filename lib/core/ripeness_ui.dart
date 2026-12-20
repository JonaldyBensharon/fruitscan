import 'package:flutter/material.dart';
import '../models/classification_result.dart';

extension RipenessUi on Ripeness {
  Color get uiColor => switch (this) {
        Ripeness.fresh => const Color(0xFFEF6C00),
        Ripeness.green => const Color(0xFF4CAF50),
        Ripeness.rotten => const Color(0xFF6D4C41),
        Ripeness.blackspotted => const Color(0xFF37474F),
        Ripeness.cankered => const Color(0xFFC62828),
      };

  String get advice => switch (this) {
        Ripeness.fresh => 'Matang dan kualitasnya baik, siap dikonsumsi.',
        Ripeness.green =>
          'Warna kulit kehijauan. Namun, kondisi ini tidak segera berarti jeruk belum matang. Periksa aroma, '
              'kekenyalan, dan rasanya sebelum memutuskan.',
        Ripeness.rotten =>
          'Jeruk sudah busuk. Sebaiknya dibuang dan dipisahkan dari yang lain.',
        Ripeness.blackspotted =>
          'Ada bercak hitam di kulit. Periksa dan pisahkan dari jeruk sehat.',
        Ripeness.cankered =>
          'Tanda terinfeksi penyakit (canker). Pisahkan agar tidak menular.',
      };
}
