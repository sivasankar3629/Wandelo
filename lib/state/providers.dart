import 'package:flutter/foundation.dart';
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

  /// Cheapest place to sleep, indoors or in a tent. Null when none is priced.
  Discovery? cheapestBed(String destinationId) => _cheapest([
    for (final p in postsIn(destinationId))
      if ((p.category == DiscoveryCategory.stay ||
              p.category == DiscoveryCategory.camping) &&
          p.price?.unit == PriceUnit.night)
        p,
  ]);

  /// What a careful day costs here. Null until travellers have shared a bed, a
  /// meal and a ride, because a partial total would be misleading.
  DayCost? dayCost(String destinationId) {
    final here = postsIn(destinationId);
    final bed = cheapestBed(destinationId)?.price;
    final ride = _cheapest([
      for (final p in here)
        if (p.category == DiscoveryCategory.vehicle &&
            p.price?.unit == PriceUnit.day)
          p,
    ])?.price;
    // The middle price, since the cheapest food is often only a cup of chai.
    final plates = [
      for (final p in here)
        if (p.category == DiscoveryCategory.food)
          if (p.price case final price? when price.unit == PriceUnit.plate)
            price.max ?? price.min,
    ]..sort();
    if (bed == null || ride == null || plates.isEmpty) return null;
    return DayCost(
      bed: bed.min,
      meals: 2 * plates[plates.length ~/ 2],
      ride: ride.min,
    );
  }

  /// Posts [post] can fairly be compared with: same place, kind and unit,
  /// cheapest first. Includes [post] itself.
  List<Discovery> pricePeers(Discovery post) => sortPosts([
    for (final p in postsIn(post.destinationId))
      if (p.category == post.category &&
          p.price != null &&
          p.price?.unit == post.price?.unit)
        p,
  ], PostSort.cheapest);

  List<Discovery> postsOf(DiscoveryCategory category) => [
    for (final p in posts)
      if (p.category == category) p,
  ];

  static Discovery? _cheapest(List<Discovery> priced) => priced.isEmpty
      ? null
      : priced.reduce((a, b) => b.price!.min < a.price!.min ? b : a);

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

/// Rupees for one day on a budget.
@immutable
class DayCost {
  const DayCost({required this.bed, required this.meals, required this.ride});

  final int bed;

  /// Two meals.
  final int meals;
  final int ride;

  int get total => bed + meals + ride;
}

final catalogueProvider = FutureProvider<Catalogue>((ref) async {
  final repository = ref.watch(repositoryProvider);
  final (destinations, posts) = await (
    repository.destinations(),
    repository.discoveries(),
  ).wait;
  return Catalogue(destinations, posts);
});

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
  mostHelpful('Most helpful'),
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
      PostSort.mostHelpful => b.helpfulCount.compareTo(a.helpfulCount),
      PostSort.cheapest => (a.price?.min ?? 0).compareTo(b.price?.min ?? 0),
    };
    return order != 0 ? order : newest(a, b);
  });
}

/// Round price limits that split [prices] into useful steps. Empty when there
/// are too few prices for a limit to help.
List<int> priceCaps(Iterable<int> prices) {
  final sorted = [...prices]..sort();
  if (sorted.length < 3) return const [];
  int roundUp(int value) {
    final step = value < 100
        ? 10
        : value < 500
        ? 50
        : 100;
    return (value / step).ceil() * step;
  }

  return {
    for (final share in [0.25, 0.5, 0.75])
      roundUp(sorted[(sorted.length * share).ceil() - 1]),
  }.where((cap) => cap < sorted.last).toList();
}
