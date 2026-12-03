import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../player/audio/quran_audio_handler.dart';
import '../../player/cubit/player_cubit.dart';
import '../cubit/radio_cubit.dart';
import '../widgets/radio_controls.dart';
import '../widgets/station_dial.dart';
import '../../catalog/widgets/reciter_list_sheet.dart';
import '../widgets/station_mini_list.dart';
import '../widgets/volume_knob.dart';
import '../widgets/tuning_knob.dart';
import '../../../l10n/l10n.dart';

/// Tab 2 "البث المباشر". The tab stays alive (StatefulShellRoute), so the
/// RadioCubit is created once and keeps the dial position across tabs;
/// playback itself is global and continues on any tab.
class RadioScreen extends StatelessWidget {
  const RadioScreen({super.key, this.stationId});

  /// From `/live?station=<reciterId>`: tune to this reciter on open.
  final String? stationId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RadioCubit(context.read<PlayerCubit>().handler),
      child: _StationLink(stationId: stationId, child: const _RadioView()),
    );
  }
}

/// Applies a `?station=` link once, then rewrites the location to plain
/// `/live`. Why the rewrite: the tab is kept alive, so a second link to the
/// same reciter would otherwise look unchanged and be ignored.
class _StationLink extends StatefulWidget {
  const _StationLink({required this.stationId, required this.child});

  final String? stationId;
  final Widget child;

  @override
  State<_StationLink> createState() => _StationLinkState();
}

class _StationLinkState extends State<_StationLink> {
  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(covariant _StationLink old) {
    super.didUpdateWidget(old);
    if (widget.stationId != old.stationId) _apply();
  }

  void _apply() {
    final id = widget.stationId;
    if (id == null) return;
    // After this frame: we can't navigate or emit during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RadioCubit>().openStation(id);
      context.go('/live');
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _RadioView extends StatelessWidget {
  const _RadioView();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      // Light: cream backdrop. Dark: the app's #121212.
      // TODO: swap for the arches background image.
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.ink
          : RadioColors.backdrop,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          // Mini player now sits above the tab bar, outside this body.
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          child: Column(
            children: [
              const _Header(),
              SizedBox(height: 20.h),
              const _RadioCabinet(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 7.r, color: AppColors.liveRed),
            SizedBox(width: 6.w),
            // Not the Figma's "من القاهرة منذ ١٩٦٤": that line presents the app
            // as the official station.
            Flexible(
              child: Text(context.l10n.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.muted)),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          context.l10n.appName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34.sp,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
            height: 1.2,
          ),
        ),
        Text(context.l10n.radioSlogan,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.muted)),
      ],
    );
  }
}

class _RadioCabinet extends StatelessWidget {
  const _RadioCabinet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [RadioColors.woodLight, RadioColors.woodDark],
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 24, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        children: [
          const _SpeakerGrille(),
          SizedBox(height: 12.h),
          BlocBuilder<RadioCubit, RadioState>(
            buildWhen: (a, b) => a.index != b.index,
            builder: (context, radio) {
              // Only errors of a reciter station (not Cairo radio's).
              final error = context.select((PlayerCubit c) =>
                  c.state.isLive && c.state.stationId == null
                      ? c.state.error
                      : null);
              return StationDial(
                stations: radio.stations,
                index: radio.index,
                onChanged: context.read<RadioCubit>().select,
                errorText: error == null
                    ? null
                    : error == WifiOnlyBlocked.code
                        ? context.l10n.wifiOnlyBlocked
                        : context.l10n.stationError,
                onRetry: context.read<RadioCubit>().togglePlay,
              );
            },
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.fromLTRB(10.w, 14.h, 10.w, 10.h),
            decoration: BoxDecoration(
              color: RadioColors.panel,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: const Column(
              children: [
                _NowTuned(),
                SizedBox(height: 12),
                _Controls(),
                SizedBox(height: 16),
                _BottomDeck(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeakerGrille extends StatelessWidget {
  const _SpeakerGrille();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          height: 10.h,
          margin: EdgeInsets.symmetric(vertical: 3.h),
          decoration: BoxDecoration(
            color: const Color(0xFF1B0F07),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: RadioColors.brassDark),
          ),
        ),
      ),
    );
  }
}

/// Station name under the needle + whether it's what's on air.
class _NowTuned extends StatelessWidget {
  const _NowTuned();

  @override
  Widget build(BuildContext context) {
    final station = context.select((RadioCubit c) => c.state.current);
    final onAir = context.select((PlayerCubit c) =>
        c.state.isLive && c.state.playing && c.state.reciterId == station.id);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (onAir) ...[
          Icon(Icons.circle, size: 8.r, color: AppColors.liveRed),
          SizedBox(width: 6.w),
        ],
        Flexible(
          child: Text(
            station.displayName(context.lang),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: RadioColors.label,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final radio = context.read<RadioCubit>();
    final stationId = context.select((RadioCubit c) => c.state.current.id);
    final player = context.watch<PlayerCubit>().state;
    // The key shows "pause" only when THIS station is the one playing.
    final thisPlaying =
        player.isLive && player.playing && player.reciterId == stationId;
    return RadioControls(
      playing: thisPlaying,
      buffering: player.isLive && player.buffering && player.reciterId == stationId,
      onPrevious: radio.previous,
      onNext: radio.next,
      onTogglePlay: radio.togglePlay,
    );
  }
}

/// Bottom of the panel (Figma layout, right → left in RTL):
/// station list + "قائمة كاملة" · "اختيار القارئ" knob · "الصوت" knob.
class _BottomDeck extends StatelessWidget {
  const _BottomDeck();

  @override
  Widget build(BuildContext context) {
    final radio = context.read<RadioCubit>();
    final rs = context.watch<RadioCubit>().state;
    final volume = context.select((PlayerCubit c) => c.state.volume);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: StationMiniList(
            stations: rs.stations,
            index: rs.index,
            onSelect: radio.select,
            onOpenFullList: () => showReciterListSheet(
              context,
              // Radio list = stations only (the 4 without a stream stay on
              // the shelf, per the product decision).
              reciters: rs.stations,
              currentId: rs.current.id,
              onPlay: (r) => radio.playStation(rs.stations.indexOf(r)),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        TuningKnob(index: rs.index, onNext: radio.next, onPrevious: radio.previous),
        SizedBox(width: 8.w),
        VolumeKnob(volume: volume, onChanged: radio.setVolume),
      ],
    );
  }
}
