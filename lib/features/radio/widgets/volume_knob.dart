import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import 'brass_knob.dart';
import '../../../l10n/l10n.dart';

/// "الصوت" knob. Drag up/right to raise, or tap −/+. Rotation maps the
/// volume 0..1 onto a 270° sweep, like a real knob.
class VolumeKnob extends StatelessWidget {
  const VolumeKnob({
    super.key,
    required this.volume,
    required this.onChanged,
  });

  final double volume;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          slider: true,
          label: context.l10n.volume,
          // increased/decreasedValue are required with onIncrease/Decrease.
          value: '${(volume * 100).round()}%',
          increasedValue: '${((volume + 0.1).clamp(0, 1) * 100).round()}%',
          decreasedValue: '${((volume - 0.1).clamp(0, 1) * 100).round()}%',
          onIncrease: () => onChanged((volume + 0.1).clamp(0, 1)),
          onDecrease: () => onChanged((volume - 0.1).clamp(0, 1)),
          child: GestureDetector(
            onPanUpdate: (d) =>
                onChanged((volume + (d.delta.dx - d.delta.dy) / 200).clamp(0, 1)),
            child: BrassKnob(turns: -0.375 + 0.75 * volume, size: 56.r),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Tiny(icon: Icons.add, onTap: () => onChanged((volume + 0.1).clamp(0, 1))),
            SizedBox(width: 18.w),
            _Tiny(icon: Icons.remove, onTap: () => onChanged((volume - 0.1).clamp(0, 1))),
          ],
        ),
        KnobLabel(text: context.l10n.volume, icon: Icons.volume_up),
      ],
    );
  }
}

class _Tiny extends StatelessWidget {
  const _Tiny({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 18,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 16.r, color: RadioColors.label),
      ),
    );
  }
}
