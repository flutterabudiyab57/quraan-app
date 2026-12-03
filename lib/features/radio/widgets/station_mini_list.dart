import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/reciter.dart';
import '../../../l10n/l10n.dart';

/// The short station list beside the tuning knob (Figma 21:456): glowing dot
/// on the current station, brown dots on the others, then "قائمة كاملة".
/// Shows a window of [visible] stations around the current one.
class StationMiniList extends StatelessWidget {
  const StationMiniList({
    super.key,
    required this.stations,
    required this.index,
    required this.onSelect,
    required this.onOpenFullList,
    this.visible = 4,
  });

  final List<Reciter> stations;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onOpenFullList;
  final int visible;

  @override
  Widget build(BuildContext context) {
    final n = stations.length;
    final count = visible.clamp(1, n);
    final start = (index - count ~/ 2).clamp(0, n - count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = start; i < start + count; i++)
          _Row(
            text: stations[i].displayName(context.lang),
            selected: i == index,
            onTap: () => onSelect(i),
          ),
        SizedBox(height: 4.h),
        _Row(
          text: context.l10n.fullList,
          selected: false,
          trailing: Icons.format_list_bulleted,
          onTap: onOpenFullList,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.text,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 5.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5.sp,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) ...[
              Icon(trailing, size: 14.r, color: Colors.white),
              SizedBox(width: 6.w),
            ],
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 11.r,
              height: 11.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? null : RadioColors.dotIdle,
                gradient: selected
                    ? const RadialGradient(colors: [
                        Color(0xFFFF964A),
                        Color(0xFFFFCBA4),
                        Colors.white,
                      ])
                    : null,
                boxShadow: selected
                    ? const [
                        BoxShadow(color: Color(0xFFE66F25), blurRadius: 6.75, spreadRadius: 2.25),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
