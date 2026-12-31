import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/destination_screen.dart';
import '../features/destinations_screen.dart';
import '../features/explore_screen.dart';
import '../features/post_screen.dart';
import '../features/profile_screen.dart';
import '../features/saved_screen.dart';
import '../features/search_screen.dart';
import 'shell.dart';

GoRouter createRouter({String initialLocation = '/'}) {
  final root = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: root,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const ExploreScreen(),
                routes: [
                  GoRoute(
                    path: 'destinations',
                    builder: (_, _) => const DestinationsScreen(),
                  ),
                  GoRoute(
                    path: 'destinations/:id',
                    builder: (_, state) {
                      final id = state.pathParameters['id']!;
                      // Keyed so filters reset when the destination changes.
                      return DestinationScreen(key: ValueKey(id), id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/saved', builder: (_, _) => const SavedScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: root,
        builder: (_, state) =>
            SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(
        path: '/post/:id',
        parentNavigatorKey: root,
        builder: (_, state) => PostScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
}
