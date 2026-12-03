import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/surah_names.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import '../cubit/player_cubit.dart';
import 'now_playing_bar.dart';
import 'player_error_text.dart';

/// Full player (Figma "المشغّل" 0:444), opened from the mini player.
///
/// A draggable sheet on the root navigator, so it covers the tabs and the
/// mini player, and drags down to close like the mini player it came from.
/// [onOpenSource] goes to the reciter page or the station tab.
Future<void> showExpandedPlayer(
  BuildContext context, {
  required VoidCallback onOpenSource,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => ExpandedPlayer(
        scrollController: scroll,
        onOpenSource: onOpenSource,
      ),
    ),
  );
}

class ExpandedPlayer extends StatelessWidget {
  const ExpandedPlayer({
    super.key,
    required this.onOpenSource,
    this.scrollController,
  });

  final VoidCallback onOpenSource;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = context.watch<PlayerCubit>().state;
    // Playback stopped while open (or nothing loaded): nothing to show.
    if (!s.hasItem) return const SizedBox.shrink();

    final reciter = s.reciterId == null ? null : reciterById(s.reciterId!);
    final title = reciter?.displayName(context.lang) ?? s.item!.title;
    final subtitle = s.isLive
        ? l10n.live
        : (s.surah != null
            ? l10n.surahName(surahName(s.surah!, context.lang))
            : '');
    final player = context.read<PlayerCubit>();
    // Reciter stations and surah lists can skip; the Cairo radio is one
    // station, so its skip buttons would only reload the same stream.
    final canSkip = s.stationId == null;

    void closeThen(VoidCallback f) {
      Navigator.of(context).pop();
      f();
    }

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 32.h),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxxl.r),
            child: SizedBox.square(
              dimension: 260.r,
              child: reciter != null
                  ? ReciterPortrait(reciter: reciter)
                  : ColoredBox(
                      color: AppColors.liveRed.withValues(alpha: 0.12),
                      child: Icon(Icons.cell_tower,
                          size: 96.r, color: AppColors.liveRed),
                    ),
            ),
          ),
        ),
        SizedBox(height: AppGap.xxxl.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: AppGap.s.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15.sp, color: AppColors.textMuted),
        ),
        if (s.error != null) ...[
          SizedBox(height: AppGap.s.h),
          Text(
            playerErrorText(l10n, s.error!),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: AppColors.liveRed),
          ),
        ],
        SizedBox(height: AppGap.xl.h),
        // Live streams have no length or position: show a chip instead.
        if (s.isLive)
          Center(child: _LiveChip(label: l10n.live))
        else
          const NowPlayingBar(),
        SizedBox(height: AppGap.l.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 36.r,
              // RTL: previous sits on the right; skip icons don't mirror.
              onPressed: canSkip ? player.previous : null,
              icon: const Icon(Icons.skip_next),
              tooltip: l10n.previous,
            ),
            SizedBox(width: AppGap.xxxl.w),
            SizedBox.square(
              dimension: 72.r,
              child: FilledButton(
                onPressed: player.togglePlay,
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                ),
                child: s.buffering
                    ? SizedBox.square(
                        dimension: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : Icon(
                        s.playing ? Icons.pause : Icons.play_arrow,
                        size: 36.r,
                        semanticLabel: s.playing ? l10n.pause : l10n.play,
                      ),
              ),
            ),
            SizedBox(width: AppGap.xxxl.w),
            IconButton(
              iconSize: 36.r,
              onPressed: canSkip ? player.next : null,
              icon: const Icon(Icons.skip_previous),
              tooltip: l10n.next,
            ),
          ],
        ),
        SizedBox(height: AppGap.xxxl.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => closeThen(onOpenSource),
                icon: Icon(reciter != null && !s.isLive
                    ? Icons.person_outline
                    : Icons.radio),
                label: Text(reciter != null && !s.isLive
                    ? l10n.openReciterPage
                    : l10n.openStation),
              ),
            ),
            SizedBox(width: AppGap.l.w),
            Expanded(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.keyboard_arrow_down),
                label: Text(l10n.expandedMinimize),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.liveRed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8.r, color: Colors.white),
          SizedBox(width: AppGap.s.w),
          Text(label,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
