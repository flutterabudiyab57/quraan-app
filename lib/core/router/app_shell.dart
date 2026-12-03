import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/player/cubit/player_cubit.dart';
import '../../features/player/widgets/expanded_player.dart';
import '../../features/player/widgets/mini_player.dart';
import '../../l10n/l10n.dart';

/// Bottom tabs + the global mini player sitting right above them.
///
/// The mini player is part of the shell (not of a tab) so it stays visible
/// on every tab and survives tab switches; playback itself lives in
/// PlayerCubit above MaterialApp.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTab(int index) => navigationShell.goBranch(
        index,
        // Tapping the current tab again pops it back to its root
        // (e.g. reciter page -> shelf).
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // NavigationBar already pads for the system inset, so the mini
          // player must not add it a second time.
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            // Tap: full player; its "reciter page / station" button navigates.
            child: MiniPlayer(
              onTap: () => showExpandedPlayer(
                context,
                onOpenSource: () => _openNowPlaying(context),
              ),
            ),
          ),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onTab,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.library_music_outlined),
                selectedIcon: Icon(Icons.library_music),
                label: context.l10n.tabReciters,
              ),
              NavigationDestination(
                icon: Icon(Icons.radio_outlined),
                selectedIcon: Icon(Icons.radio),
                label: context.l10n.tabLive,
              ),
              NavigationDestination(
                icon: Icon(Icons.cell_tower_outlined),
                selectedIcon: Icon(Icons.cell_tower),
                label: context.l10n.tabQuranRadio,
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: context.l10n.tabSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Opens the source of what is playing: the live tab for a station,
  /// otherwise the reciter's page inside the reciters tab.
  void _openNowPlaying(BuildContext context) {
    final s = context.read<PlayerCubit>().state;
    if (s.stationId != null) {
      context.go('/quran-radio');
    } else if (s.isLive || s.reciterId == null) {
      context.go('/live');
    } else {
      context.go('/reciters/${s.reciterId}');
    }
  }
}
