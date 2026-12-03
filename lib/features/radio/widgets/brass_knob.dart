import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';

/// Shared brass knob face with a tick ring, used by the volume and the
/// station knobs. [turns] is the rotation (1 = full turn).
class BrassKnob extends StatelessWidget {
  const BrassKnob({super.key, required this.turns, this.size});

  final double turns;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final d = size ?? 64.r;
    return SizedBox.square(
      dimension: d + 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Tick ring (static), like the dotted scale around the Figma knobs.
          CustomPaint(size: Size.square(d + 14), painter: _TickRing()),
          AnimatedRotation(
            turns: turns,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: Container(
              width: d,
              height: d,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  colors: [Color(0xFFF6C987), RadioColors.brass, RadioColors.brassDark],
                  stops: [0, 0.55, 1],
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
                ],
              ),
              child: Align(
                alignment: const Alignment(0, -0.72),
                child: Container(
                  width: 5.r,
                  height: 5.r,
                  decoration: const BoxDecoration(
                    color: RadioColors.panel,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TickRing extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    final p = Paint()..color = RadioColors.labelWarm.withValues(alpha: 0.7);
    const n = 24;
    for (var i = 0; i < n; i++) {
      // 270° arc, open at the bottom.
      final a = (135 + 270 * i / (n - 1)) * 3.1415926535 / 180;
      canvas.drawCircle(c + Offset.fromDirection(a, r), 1.3, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Label under a knob, e.g. "الصوت" with an icon (Figma 13:425 / 13:230).
class KnobLabel extends StatelessWidget {
  const KnobLabel({super.key, required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Capped to about a knob's width and scaled down if longer, so English
    // labels ("Choose reciter") don't overflow the bottom deck.
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 84.w),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text,
                maxLines: 1,
                style: TextStyle(
                    color: RadioColors.labelWarm,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700)),
            SizedBox(width: 4.w),
            Icon(icon, size: 14.r, color: RadioColors.labelWarm),
          ],
        ),
      ),
    );
  }
}
