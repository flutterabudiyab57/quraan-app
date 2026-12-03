import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../player/audio/quran_audio_handler.dart';
import '../../player/cubit/player_cubit.dart';
import '../cubit/quran_radio_cubit.dart';
import '../../../l10n/l10n.dart';

/// Tab 3: Cairo Holy Quran Radio, live.
/// Layout from the plan (§5 tab 3): majlis image, station title, red
/// "on air" chip, big play button, volume. The station name is used as the
/// station's title only; never the app name, and no official arch logo.
class QuranRadioScreen extends StatelessWidget {
  const QuranRadioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuranRadioCubit(context.read<PlayerCubit>().handler),
      child: const _QuranRadioView(),
    );
  }
}

class _QuranRadioView extends StatelessWidget {
  const _QuranRadioView();

  @override
  Widget build(BuildContext context) {
    final status = context.watch<QuranRadioCubit>().state;
    final cubit = context.read<QuranRadioCubit>();
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxxl.r),
            child: AspectRatio(
              aspectRatio: 1728 / 1117,
              child: Image.asset(
                'assets/images/backgrounds/radio_majlis.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: RadioColors.backdrop),
              ),
            ),
          ),
          SizedBox(height: AppGap.xxxl.h),
          Text(
            l10n.quranRadioTitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: AppGap.s.h),
          Text(
            l10n.quranRadioSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
          ),
          SizedBox(height: AppGap.l.h),
          Center(child: _OnAirChip(active: status == QuranRadioStatus.playing)),
          SizedBox(height: AppGap.xxxl.h),
          Center(
            child: _BigPlayButton(status: status, onTap: cubit.togglePlay),
          ),
          if (status == QuranRadioStatus.error) ...[
            SizedBox(height: AppGap.l.h),
            Text(
              context.select((PlayerCubit c) => c.state.error) ==
                      WifiOnlyBlocked.code
                  ? l10n.wifiOnlyBlocked
                  : l10n.quranRadioError,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: AppColors.liveRed),
            ),
            Center(
              child: TextButton(
                onPressed: cubit.retry,
                child: Text(l10n.retry),
              ),
            ),
          ],
          SizedBox(height: AppGap.xxxl.h),
          const _VolumeRow(),
          SizedBox(height: AppGap.xxxl.h),
          Text(
            l10n.quranRadioDisclaimer,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.sp, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// Figma 21:464 pill: red dot + "على الهواء". Grey while not playing.
class _OnAirChip extends StatelessWidget {
  const _OnAirChip({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: active ? AppColors.liveRed : AppColors.stroke.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle,
              size: 8.r, color: active ? Colors.white : AppColors.muted),
          SizedBox(width: AppGap.s.w),
          Text(
            context.l10n.onAir,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _BigPlayButton extends StatelessWidget {
  const _BigPlayButton({required this.status, required this.onTap});

  final QuranRadioStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final playing = status == QuranRadioStatus.playing;
    return SizedBox.square(
      dimension: 88.r,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
        child: status == QuranRadioStatus.connecting
            ? SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Theme.of(context).colorScheme.onPrimary),
              )
            : Icon(
                playing ? Icons.pause : Icons.play_arrow,
                size: 44.r,
                semanticLabel: playing ? context.l10n.pause : context.l10n.play,
              ),
      ),
    );
  }
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow();

  @override
  Widget build(BuildContext context) {
    final volume = context.select((PlayerCubit c) => c.state.volume);
    return Row(
      children: [
        const Icon(Icons.volume_down, color: AppColors.muted),
        Expanded(
          child: Slider(
            value: volume.clamp(0.0, 1.0),
            onChanged: context.read<QuranRadioCubit>().setVolume,
            activeColor: AppColors.liveRed,
            semanticFormatterCallback: (v) =>
                context.l10n.volumePercent((v * 100).round()),
          ),
        ),
        const Icon(Icons.volume_up, color: AppColors.muted),
      ],
    );
  }
}
