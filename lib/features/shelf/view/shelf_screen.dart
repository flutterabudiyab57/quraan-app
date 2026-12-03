import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/reciter.dart';
import '../../player/cubit/player_cubit.dart';
import '../widgets/tape_card.dart';
import '../widgets/wood_shelf.dart';

/// Home: "الرف". Two shelves × 5 tapes, ordered by birth year.
/// Every reciter is here, including the 4 that have no radio station.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playingId = context.select((PlayerCubit c) =>
        c.state.playing ? c.state.reciterId : null);
    final top = kReciters.take(5).toList();
    final bottom = kReciters.skip(5).toList();

    Widget tape(Reciter r) => TapeCard(
          reciter: r,
          playing: r.id == playingId,
          onTap: () => context.go('/reciters/${r.id}'),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Text(kAppName,
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
                const Spacer(),
                _OnAirButton(onTap: () => context.go('/live')),
              ],
            ),
          ),
          SizedBox(height: 28.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, size: 7.r, color: AppColors.liveRed),
              SizedBox(width: 6.w),
              Text('تلاوات كبار القرّاء المصريين',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.muted)),
            ],
          ),
          Text(
            kAppName,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 34.sp, fontWeight: FontWeight.w800, height: 1.3),
          ),
          SizedBox(height: 28.h),
          WoodShelf(children: [for (final r in top) tape(r)]),
          SizedBox(height: 36.h),
          WoodShelf(children: [for (final r in bottom) tape(r)]),
          SizedBox(height: 20.h),
          Text(
            'اضغط على أي شريط لتسمعه.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

/// "على الهواء" pill → radio.
class _OnAirButton extends StatelessWidget {
  const _OnAirButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 7.r, color: AppColors.liveRed),
              SizedBox(width: 6.w),
              Text('على الهواء',
                  style: TextStyle(color: Colors.white, fontSize: 12.sp)),
            ],
          ),
        ),
      ),
    );
  }
}
