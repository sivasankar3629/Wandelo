import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/discovery_repository.dart';
import '../data/local_store.dart';
import '../data/models.dart';

final repositoryProvider = Provider<DiscoveryRepository>(
  (ref) => SampleDiscoveryRepository(),
);

/// Overridden in `main` once the on-device store is open.
final localStoreProvider = Provider<LocalStore>((ref) => MemoryLocalStore());

/// Destinations and posts together, since every screen needs both.
class Catalogue {
  Catalogue(this.destinations, this.posts)
    : _destinations = {for (final d in destinations) d.id: d},
      _posts = {for (final p in posts) p.id: p};

  final List<Destination> destinations;
  final List<Discovery> posts;
  final Map<String, Destination> _destinations;
  final Map<String, Discovery> _posts;

  Destination? destination(String id) => _destinations[id];
  Discovery? post(String id) => _posts[id];

  List<Discovery> postsIn(String destinationId) => [
    for (final p in posts)
      if (p.destinationId == destinationId) p,
  ];

  /// Destinations that have posts, busiest first.
  late final List<Destination> popular = () {
    final counts = <String, int>{};
    for (final p in posts) {
      counts.update(p.destinationId, (n) => n + 1, ifAbsent: () => 1);
    }
    return destinations.where((d) => counts.containsKey(d.id)).toList()
      ..sort((a, b) => counts[b.id]!.compareTo(counts[a.id]!));
  }();
}

final catalogueProvider = FutureProvider<Catalogue>((ref) async {
  final repository = ref.watch(repositoryProvider);
  final (destinations, posts) = await (
    repository.destinations(),
    repository.discoveries(),
  ).wait;
  return Catalogue(destinations, posts);
});

/// Saved post ids, newest first. Stored on the device.
final savedPostsProvider = NotifierProvider<SavedPosts, List<String>>(
  SavedPosts.new,
);

class SavedPosts extends Notifier<List<String>> {
  static const _key = 'saved_posts';

  @override
  List<String> build() => ref.watch(localStoreProvider).read(_key);

  void toggle(String id) {
    state = state.contains(id)
        ? [
            for (final other in state)
              if (other != id) other,
          ]
        : [id, ...state];
    ref.read(localStoreProvider).write(_key, state);
  }
}

/// Recently opened destination ids, newest first.
final recentDestinationsProvider =
    NotifierProvider<RecentDestinations, List<String>>(RecentDestinations.new);

class RecentDestinations extends Notifier<List<String>> {
  static const _key = 'recent_destinations';

  @override
  List<String> build() => ref.watch(localStoreProvider).read(_key);

  void add(String id) {
    state = [id, ...state.where((other) => other != id)].take(5).toList();
    ref.read(localStoreProvider).write(_key, state);
  }

  void clear() {
    state = const [];
    ref.read(localStoreProvider).write(_key, state);
  }
}

enum PostSort {
  newest('Newest'),
  topRated('Top rated'),
  cheapest('Lowest price');

  const PostSort(this.label);
  final String label;
}

/// Price order only makes sense when every price uses the same unit: a ₹100
/// plate is not "cheaper" than an ₹800 night.
bool canSortByPrice(List<Discovery> posts) {
  final units = {for (final p in posts) p.price?.unit};
  return posts.length > 1 && units.length == 1 && units.single != null;
}

List<Discovery> sortPosts(List<Discovery> posts, PostSort sort) {
  int newest(Discovery a, Discovery b) => b.postedAt.compareTo(a.postedAt);
  return [...posts]..sort((a, b) {
    final order = switch (sort) {
      PostSort.newest => 0,
      PostSort.topRated => (b.rating ?? 0).compareTo(a.rating ?? 0),
      PostSort.cheapest => (a.price?.min ?? 0).compareTo(b.price?.min ?? 0),
    };
    return order != 0 ? order : newest(a, b);
  });
}
