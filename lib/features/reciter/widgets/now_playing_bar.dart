import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../player/cubit/player_cubit.dart';

/// Progress slider for the current surah. Position comes from a stream, not
/// the cubit state, so only this widget rebuilds while audio plays.
class NowPlayingBar extends StatefulWidget {
  const NowPlayingBar({super.key});

  @override
  State<NowPlayingBar> createState() => _NowPlayingBarState();
}

class _NowPlayingBarState extends State<NowPlayingBar> {
  double? _dragValue; // while dragging, don't jump with the stream

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerCubit>();
    return StreamBuilder<Duration?>(
      stream: player.durationStream,
      builder: (context, durSnap) {
        final total = durSnap.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, posSnap) {
            final pos = posSnap.data ?? Duration.zero;
            final max = total.inMilliseconds.toDouble();
            final value =
                _dragValue ?? pos.inMilliseconds.clamp(0, max).toDouble();
            return Row(
              children: [
                Text(_fmt(pos), style: TextStyle(fontSize: 11.sp)),
                Expanded(
                  child: Slider(
                    value: max > 0 ? value : 0,
                    max: max > 0 ? max : 1,
                    activeColor: AppColors.ink,
                    inactiveColor: const Color(0xFFDDDDDD),
                    onChanged: max > 0 ? (v) => setState(() => _dragValue = v) : null,
                    onChangeEnd: (v) {
                      player.seek(Duration(milliseconds: v.round()));
                      setState(() => _dragValue = null);
                    },
                  ),
                ),
                Text(_fmt(total), style: TextStyle(fontSize: 11.sp)),
              ],
            );
          },
        );
      },
    );
  }
}
