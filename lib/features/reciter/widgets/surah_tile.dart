import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/surah_names.dart';
import '../../catalog/domain/surah_track.dart';

class SurahTile extends StatelessWidget {
  const SurahTile({
    super.key,
    required this.track,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
  });

  final SurahTrack track;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE6E6E6))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('سورة',
                      style: TextStyle(fontSize: 10.sp, color: AppColors.muted)),
                  Text(
                    surahName(track.surah),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: isCurrent ? AppColors.liveRed : AppColors.ink,
                    ),
                  ),
                  if (track.label != null)
                    Text(track.label!,
                        style: TextStyle(fontSize: 11.sp, color: AppColors.muted)),
                ],
              ),
            ),
            Text(
              track.surah.toString().padLeft(3, '0'),
              style: TextStyle(fontSize: 11.sp, color: AppColors.muted),
            ),
            SizedBox(width: 12.w),
            Container(
              width: 34.r,
              height: 34.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? AppColors.ink : Colors.transparent,
                border: Border.all(color: AppColors.ink),
              ),
              child: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                size: 18.r,
                color: isCurrent ? Colors.white : AppColors.ink,
                semanticLabel: isPlaying ? 'إيقاف' : 'تشغيل',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
