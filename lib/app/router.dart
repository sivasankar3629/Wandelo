import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../features/browse_screen.dart';
import '../features/destination_screen.dart';
import '../features/destinations_screen.dart';
import '../features/explore_screen.dart';
import '../features/post_screen.dart';
import '../features/search_screen.dart';

GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const ExploreScreen(),
      routes: [
        GoRoute(
          path: 'browse/:category',
          redirect: (_, state) =>
              DiscoveryCategory.values.asNameMap().containsKey(
                state.pathParameters['category'],
              )
              ? null
              : '/',
          builder: (_, state) => BrowseScreen(
            category: DiscoveryCategory.values.byName(
              state.pathParameters['category']!,
            ),
          ),
        ),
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
        GoRoute(
          path: 'search',
          builder: (_, state) =>
              SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
        ),
        GoRoute(
          path: 'post/:id',
          builder: (_, state) => PostScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
