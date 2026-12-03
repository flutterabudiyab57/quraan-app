import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/l10n.dart';

/// The 5 brass keys, exactly as laid out in Figma (13:303), which reads
/// left → right like a physical radio even in an Arabic UI:
/// السابق ⏮ · ترجيع ⏪ · تشغيل / إيقاف · تقديم ⏩ · التالي ⏭.
/// So this row is forced to LTR.
///
/// Live streams can't seek, and volume has its own knob (Figma "الصوت"), so
/// ترجيع / تقديم also step to the previous / next station.
class RadioControls extends StatelessWidget {
  const RadioControls({
    super.key,
    required this.playing,
    required this.buffering,
    required this.onPrevious,
    required this.onNext,
    required this.onTogglePlay,
  });

  final bool playing;
  final bool buffering;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      // Each key gets an equal share of the width: the labels are wider
      // than the keys and overflowed a 390dp phone (75px) before.
      child: Row(
        children: [
          _Key(icon: Icons.skip_previous, label: context.l10n.previous, onTap: onPrevious),
          _Key(icon: Icons.fast_rewind, label: context.l10n.keyRewind, onTap: onPrevious),
          _Key(
            icon: playing ? Icons.pause : Icons.play_arrow,
            label: context.l10n.playPause,
            onTap: onTogglePlay,
            primary: true,
            busy: buffering,
          ),
          _Key(icon: Icons.fast_forward, label: context.l10n.keyForward, onTap: onNext),
          _Key(icon: Icons.skip_next, label: context.l10n.next, onTap: onNext),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final size = primary ? 62.r : 50.r;
    return Expanded(
      flex: primary ? 5 : 4,
      child: Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: Container(
              width: size,
              height: 44.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: primary
                      ? const [Color(0xFFF2B866), RadioColors.brassDark]
                      : const [RadioColors.woodLight, RadioColors.panel],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: RadioColors.brass, width: 1.2),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: RadioColors.label),
                    )
                  : Icon(icon, color: RadioColors.label, size: 22.r),
            ),
          ),
          SizedBox(height: 4.h),
          // Shrinks a long label (e.g. English) instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label,
                maxLines: 1,
                style: TextStyle(
                    color: RadioColors.label,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      ),
    );
  }
}
