import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import '../../../l10n/l10n.dart';

/// One row of the Reciters tab list view: the light card from the Figma
/// landing-page reciter list (photo + name), plus tagline and years.
/// Tapping anywhere opens the reciter page, where the user picks a surah.
class ReciterTile extends StatelessWidget {
  const ReciterTile({
    super.key,
    required this.reciter,
    required this.onTap,
    this.playing = false,
  });

  final Reciter reciter;
  final VoidCallback onTap;

  /// True while this reciter is the one playing (surah or live station).
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        side: BorderSide(
          color: playing ? AppColors.liveRed : Colors.transparent,
          width: AppStroke.m,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppGap.m.r),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.s.r),
                child: SizedBox.square(
                  dimension: 64.r,
                  child: ReciterPortrait(reciter: reciter),
                ),
              ),
              SizedBox(width: AppGap.l.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reciter.displayName(context.lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (reciter.displayTagline(context.lang).isNotEmpty)
                      Text(
                        reciter.displayTagline(context.lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12.sp, color: AppColors.textMuted),
                      ),
                    Text(
                      '${reciter.born} — ${reciter.died}',
                      style: TextStyle(fontSize: 11.sp, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              if (playing)
                Icon(Icons.graphic_eq,
                    color: AppColors.liveRed,
                    size: 20.r,
                    semanticLabel: context.l10n.nowPlaying),
              if (reciter.hasRadio)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: AppGap.s.w),
                  child: Tooltip(
                    message: context.l10n.hasLiveStation,
                    child:
                        Icon(Icons.radio, color: AppColors.brass, size: 18.r),
                  ),
                ),
              Icon(rtl ? Icons.chevron_left : Icons.chevron_right,
                  color: AppColors.muted, size: 22.r),
            ],
          ),
        ),
      ),
    );
  }
}
