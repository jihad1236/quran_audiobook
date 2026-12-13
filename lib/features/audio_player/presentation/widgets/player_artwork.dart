import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

/// Rounded-square surah artwork: green gradient with a faint geometric star.
class PlayerArtwork extends StatelessWidget {
  const PlayerArtwork({
    super.key,
    this.size = 300,
    required this.arabicName,
    required this.surahNumber,
  });

  final double size;
  final String arabicName;
  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: _StarPainter())),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                arabicName,
                textAlign: TextAlign.center,
                style: AppTextStyles.arabicQuran(
                  fontSize: size * 0.2,
                  color: AppColors.softGold,
                ),
              ),
              Text(
                'SURAH $surahNumber',
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 4,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.greenLight.withValues(alpha: 0.28);
    final c = size.center(Offset.zero);
    final r = size.width * 0.42;
    canvas.drawCircle(c, r * 0.6, paint);
    canvas.drawCircle(c, r * 0.36, paint);
    for (final k in [1.0, 0.82]) {
      final path = Path();
      for (var i = 0; i < 5; i++) {
        final a = -math.pi / 2 + i * 4 * math.pi / 5;
        final p = c + Offset(math.cos(a), math.sin(a)) * (r * k);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
