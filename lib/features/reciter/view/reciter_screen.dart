import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/data/reciter_repository.dart';
import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/domain/surah_names.dart';
import '../../player/cubit/player_cubit.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import '../../shelf/widgets/tape_card.dart';
import '../cubit/reciter_cubit.dart';
import '../../player/widgets/now_playing_bar.dart';
import '../widgets/surah_tile.dart';
import '../../../l10n/l10n.dart';

class ReciterScreen extends StatelessWidget {
  const ReciterScreen({super.key, required this.reciter});

  final Reciter reciter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // key: a new cubit per reciter when navigating prev/next reciter.
      key: ValueKey(reciter.id),
      create: (context) => ReciterCubit(
        reciter: reciter,
        repository: context.read<ReciterRepository>(),
        handler: context.read<PlayerCubit>().handler,
      )..load(),
      child: const _ReciterView(),
    );
  }
}

class _ReciterView extends StatelessWidget {
  const _ReciterView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReciterCubit>().state;
    final r = state.reciter;
    final player = context.watch<PlayerCubit>().state;
    final isThis = !player.isLive && player.reciterId == r.id;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
            sliver: SliverList.list(children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  // Pop keeps the back animation; go() covers a deep link with no stack.
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/reciters'),
                  icon: const Icon(Icons.arrow_back), // auto-mirrors in RTL
                  tooltip: context.l10n.back,
                ),
              ),
              Text(context.l10n.reciterNumber(r.orderLabel),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.liveRed)),
              SizedBox(height: 6.h),
              Text(r.displayName(context.lang),
                  style: TextStyle(
                      fontSize: 36.sp, fontWeight: FontWeight.w800, height: 1.15)),
              if (r.displayTagline(context.lang).isNotEmpty)
                Text(r.displayTagline(context.lang),
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600)),
              Text('${r.born} — ${r.died}',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.muted)),
              SizedBox(height: 16.h),
              SizedBox(
                height: 280.h,
                child: ReciterPortrait(reciter: r, fit: BoxFit.contain),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Text(context.l10n.onTape,
                      style: TextStyle(fontSize: 13.sp, color: AppColors.muted)),
                  const Spacer(),
                  TapeCard(reciter: r, compact: true, playing: isThis && player.playing),
                ],
              ),
              if (r.hasRadio)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    // Opens the live tab tuned to this reciter's 24h station.
                    onPressed: () => context.go('/live?station=${r.id}'),
                    icon: Icon(Icons.radio, size: 18.r, color: AppColors.liveRed),
                    label: Text(context.l10n.reciterLive,
                        style: TextStyle(fontSize: 13.sp)),
                  ),
                ),
              const Divider(height: 24),
              if (isThis && player.surah != null) ...[
                Text(context.l10n.surahName(surahName(player.surah!, context.lang)),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800)),
                const NowPlayingBar(),
              ],
              if (state.status == ReciterStatus.ready)
                _TransportRow(isThis: isThis, playing: isThis && player.playing,
                    buffering: isThis && player.buffering),
            ]),
          ),
          ..._body(context, state, player, isThis),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 100.h),
            sliver: SliverToBoxAdapter(child: _NeighbourLinks(current: r)),
          ),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, ReciterState state,
      PlayerState player, bool isThis) {
    switch (state.status) {
      case ReciterStatus.loading:
        return [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ];
      case ReciterStatus.error:
        return [
          SliverToBoxAdapter(
            child: _Message(
              text: context.l10n.loadError,
              action: TextButton(
                onPressed: context.read<ReciterCubit>().load,
                child: Text(context.l10n.retry),
              ),
            ),
          ),
        ];
      case ReciterStatus.comingSoon:
        return [
          SliverToBoxAdapter(
            child: _Message(text: context.l10n.comingSoonRecordings),
          ),
        ];
      case ReciterStatus.ready:
        final cubit = context.read<ReciterCubit>();
        return [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList.builder(
              itemCount: state.tracks.length,
              itemBuilder: (context, i) {
                final t = state.tracks[i];
                final current = isThis && player.surah == t.surah;
                return SurahTile(
                  track: t,
                  isCurrent: current,
                  isPlaying: current && player.playing,
                  onTap: () => current
                      ? context.read<PlayerCubit>().togglePlay()
                      : cubit.playAt(i),
                );
              },
            ),
          ),
        ];
    }
  }
}

class _TransportRow extends StatelessWidget {
  const _TransportRow({
    required this.isThis,
    required this.playing,
    required this.buffering,
  });

  final bool isThis;
  final bool playing;
  final bool buffering;

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerCubit>();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            // RTL: previous sits on the right; skip icons don't mirror.
            onPressed: isThis ? player.previous : null,
            icon: const Icon(Icons.skip_next),
            tooltip: context.l10n.previous,
          ),
          SizedBox(width: 16.w),
          SizedBox.square(
            dimension: 56.r,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              onPressed: () => context
                  .read<ReciterCubit>()
                  .togglePlay(isThisReciterPlaying: playing),
              child: buffering
                  ? SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.onPrimary))
                  : Icon(playing ? Icons.pause : Icons.play_arrow, size: 28.r),
            ),
          ),
          SizedBox(width: 16.w),
          IconButton(
            onPressed: isThis ? player.next : null,
            icon: const Icon(Icons.skip_previous),
            tooltip: context.l10n.next,
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(32.r),
      child: Column(
        children: [
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: AppColors.muted)),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Footer links to the previous / next reciter on the shelf (design).
class _NeighbourLinks extends StatelessWidget {
  const _NeighbourLinks({required this.current});

  final Reciter current;

  @override
  Widget build(BuildContext context) {
    final i = kReciters.indexOf(current);
    final prev = i > 0 ? kReciters[i - 1] : null;
    final next = i < kReciters.length - 1 ? kReciters[i + 1] : null;
    final style = TextStyle(fontSize: 12.sp, color: AppColors.muted);
    // Arrows point toward the reading start/end: in RTL "previous" is on
    // the right and points right.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final back = rtl ? '→' : '←';
    final fwd = rtl ? '←' : '→';
    // Flexible + ellipsis: two long names don't fit one phone row.
    Widget link(Reciter r, String text) => Flexible(
          child: TextButton(
            onPressed: () => context.go('/reciters/${r.id}'),
            child: Text(text,
                style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (prev != null)
          link(prev, '$back ${prev.displayName(context.lang)}')
        else
          const SizedBox.shrink(),
        if (next != null) link(next, '${next.displayName(context.lang)} $fwd'),
      ],
    );
  }
}
