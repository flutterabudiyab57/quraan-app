import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/surah_names.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import '../cubit/player_cubit.dart';
import 'player_error_text.dart';
import '../../../l10n/l10n.dart';

/// Floating player pill (Figma "المشغّل", 69:328), on every screen.
/// RTL order, right → left: portrait · "الآن يبث / القارئ … / سورة …" ·
/// wave · play/pause with "بث مباشر" under it when live.
/// Hidden until something has been played.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, s) {
        if (!s.hasItem) return const SizedBox.shrink();
        final reciter = s.reciterId == null ? null : reciterById(s.reciterId!);
        final l10n = context.l10n;
        final title = reciter != null
            ? l10n.reciterTitle(reciter.displayName(context.lang))
            : s.item!.title;
        final subtitle = s.error != null
            ? playerErrorText(l10n, s.error!)
            : (s.isLive
                ? l10n.live
                : (s.surah != null
                    ? l10n.surahName(surahName(s.surah!, context.lang))
                    : ''));

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
            child: Material(
              color: AppColors.ink.withValues(alpha: 0.92),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50.r),
                side: const BorderSide(color: AppColors.stroke, width: 1.6),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(10.w, 8.h, 14.w, 8.h),
                  child: Row(
                    children: [
                      if (reciter != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14.r),
                          child: SizedBox.square(
                            dimension: 46.r,
                            child: ReciterPortrait(
                              reciter: reciter,
                              background: AppColors.liveRed,
                            ),
                          ),
                        ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(context.l10n.nowOnAir,
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 10.sp)),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: s.error != null
                                        ? AppColors.liveRed
                                        : Colors.white60,
                                    fontSize: 10.sp)),
                          ],
                        ),
                      ),
                      _Wave(active: s.playing),
                      SizedBox(width: 10.w),
                      _PlayButton(state: s),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.state});

  final PlayerState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 34.r,
          child: state.buffering
              ? const Padding(
                  padding: EdgeInsets.all(7),
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: context.read<PlayerCubit>().togglePlay,
                  icon: Icon(state.playing ? Icons.pause : Icons.play_arrow),
                  color: Colors.white,
                  tooltip: state.playing ? context.l10n.pause : context.l10n.play,
                ),
        ),
        if (state.isLive)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.live,
                  style: TextStyle(color: Colors.white, fontSize: 8.sp)),
              SizedBox(width: 3.w),
              Container(
                width: 7.r,
                height: 7.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AppColors.liveRed, width: 2),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Small red equalizer bars (Figma "wave solo"), moving only while playing.
class _Wave extends StatefulWidget {
  const _Wave({required this.active});

  final bool active;

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant _Wave old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(7, (i) {
            final t = math.sin((_c.value * 2 * math.pi) + i * 0.9);
            final h = widget.active ? 6 + 8 * (t + 1) / 2 : 4.0;
            return Container(
              width: 2.2,
              height: h.h,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: AppColors.liveRed,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
      ),
    );
  }
}
