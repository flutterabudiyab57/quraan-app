import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/reciter.dart';
import '../../player/cubit/player_cubit.dart';
import '../widgets/reciter_list_view.dart';
import '../widgets/tape_card.dart';
import '../widgets/view_toggle.dart';
import '../widgets/wood_shelf.dart';
import '../../../l10n/l10n.dart';

/// Tab 1 "المشايخ": the wooden shelf (10 tapes by birth year) or, via the
/// toggle, a searchable list. Both open `/reciters/:id`.
///
/// Mode and query are plain widget state: StatefulShellRoute keeps this tab
/// alive, so they survive tab switches without a Cubit.
class ShelfScreen extends StatefulWidget {
  const ShelfScreen({super.key});

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends State<ShelfScreen> {
  ShelfViewMode _mode = ShelfViewMode.shelf;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Reciter r) => context.go('/reciters/${r.id}');

  @override
  Widget build(BuildContext context) {
    final playingId = context
        .select((PlayerCubit c) => c.state.playing ? c.state.reciterId : null);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              mode: _mode,
              onModeChanged: (m) => setState(() => _mode = m),
            ),
          ),
          if (_mode == ShelfViewMode.shelf)
            SliverToBoxAdapter(
              child: _Shelf(playingId: playingId, onOpen: _open),
            )
          else
            ReciterListView(
              reciters: kReciters,
              controller: _search,
              playingId: playingId,
              onOpen: _open,
            ),
          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.mode, required this.onModeChanged});

  final ShelfViewMode mode;
  final ValueChanged<ShelfViewMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(context.l10n.appName,
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
              const Spacer(),
              _OnAirButton(onTap: () => context.go('/live')),
            ],
          ),
          SizedBox(height: 28.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, size: 7.r, color: AppColors.liveRed),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(context.l10n.tagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.sp, color: AppColors.muted)),
              ),
            ],
          ),
          Text(
            context.l10n.appName,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 34.sp, fontWeight: FontWeight.w800, height: 1.3),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Text(context.l10n.reciterCount(kReciters.length),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.muted)),
              const Spacer(),
              ViewToggle(mode: mode, onChanged: onModeChanged),
            ],
          ),
        ],
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.playingId, required this.onOpen});

  final String? playingId;
  final ValueChanged<Reciter> onOpen;

  @override
  Widget build(BuildContext context) {
    Widget tape(Reciter r) => TapeCard(
          reciter: r,
          playing: r.id == playingId,
          onTap: () => onOpen(r),
        );
    return Column(
      children: [
        SizedBox(height: 8.h),
        WoodShelf(children: [for (final r in kReciters.take(5)) tape(r)]),
        SizedBox(height: 36.h),
        WoodShelf(children: [for (final r in kReciters.skip(5)) tape(r)]),
        SizedBox(height: 20.h),
        Text(
          context.l10n.tapToListen,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
        ),
      ],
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
      color: Theme.of(context).colorScheme.primary,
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
              Text(context.l10n.onAir,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 12.sp)),
            ],
          ),
        ),
      ),
    );
  }
}
