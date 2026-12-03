import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import 'tape_colors.dart';
import '../../../l10n/l10n.dart';

/// One cassette on the shelf: coloured portrait strip + paper label.
/// [compact] is the small version used on the reciter page ("على الشريط").
class TapeCard extends StatelessWidget {
  const TapeCard({
    super.key,
    required this.reciter,
    this.onTap,
    this.compact = false,
    this.playing = false,
  });

  final Reciter reciter;
  final VoidCallback? onTap;
  final bool compact;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final w = compact ? 96.w : 150.w;
    final h = compact ? 46.w : 96.w;
    return Semantics(
      button: onTap != null,
      label: context.l10n.tapeOf(reciter.displayName(context.lang)),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(
              color: playing ? AppColors.liveRed : const Color(0xFFDADADA),
              width: playing ? 2 : 1,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              // RTL: label on the right, portrait strip on the left (design).
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 4.r : 8.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!compact)
                        Text(context.l10n.appName,
                            style: TextStyle(fontSize: 6.sp, color: AppColors.muted)),
                      const Spacer(),
                      Text(
                        reciter.displayName(context.lang),
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: compact ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: AppColors.ink,
                        ),
                      ),
                      if (!compact &&
                          reciter.displayTagline(context.lang).isNotEmpty)
                        Text(reciter.displayTagline(context.lang),
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: 7.sp, color: tapeColor(reciter.id))),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
              Container(
                width: compact ? 26.w : 54.w,
                color: tapeColor(reciter.id),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ReciterPortrait(
                        reciter: reciter, background: tapeColor(reciter.id)),
                    if (!compact)
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Text(reciter.orderLabel,
                            style: TextStyle(
                                fontSize: 8.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
