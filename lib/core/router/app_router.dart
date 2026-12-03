import 'package:go_router/go_router.dart';

import '../../features/catalog/data/reciters_catalog.dart';
import '../../features/quran_radio/view/quran_radio_screen.dart';
import '../../features/radio/view/radio_screen.dart';
import '../../features/reciter/view/reciter_screen.dart';
import '../../features/settings/view/about_screen.dart';
import '../../features/settings/view/settings_screen.dart';
import '../../features/shelf/view/shelf_screen.dart';
import 'app_shell.dart';

/// Four bottom tabs (docs/DESIGN_PLAN.md §4).
///
/// StatefulShellRoute.indexedStack keeps one Navigator per tab, so each tab
/// keeps its scroll position and sub-page when the user switches tabs.
/// The reciter page is a child of `/reciters`, so back returns to the shelf.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/reciters',
    routes: [
      // Old entry point; keeps any stale `go('/')` working.
      GoRoute(path: '/', redirect: (_, __) => '/reciters'),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/reciters',
              builder: (_, __) => const ShelfScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  redirect: (_, state) =>
                      reciterById(state.pathParameters['id']!) == null
                          ? '/reciters'
                          : null,
                  builder: (_, state) => ReciterScreen(
                    reciter: reciterById(state.pathParameters['id']!)!,
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/live',
              // `?station=<reciterId>` tunes the dial (reciter page link).
              builder: (_, state) => RadioScreen(
                stationId: state.uri.queryParameters['station'],
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/quran-radio',
              builder: (_, __) => const QuranRadioScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/settings',
              builder: (_, __) => const SettingsScreen(),
              routes: [
                GoRoute(
                  path: 'about',
                  builder: (_, __) => const AboutScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}
