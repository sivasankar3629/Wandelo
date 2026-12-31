import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/band.dart';
import '../widgets/common.dart';
import '../widgets/destination_row.dart';
import '../widgets/post_row.dart';

class DestinationScreen extends StatefulWidget {
  const DestinationScreen({super.key, required this.id});

  final String id;

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  DiscoveryCategory? _category;
  PostSort _sort = PostSort.newest;

  void _back() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) => BandScaffold(
    color: AppColors.deep,
    body: CatalogueBuilder(
      builder: (context, catalogue) {
        final destination = catalogue.destination(widget.id);
        if (destination == null) {
          return MessageView(
            icon: 'pin',
            title: 'Destination not found',
            message: 'It may have been removed or renamed.',
            actionLabel: 'Back to Explore',
            onAction: () => context.go('/'),
          );
        }
        return _content(catalogue, destination);
      },
    ),
  );

  Widget _content(Catalogue catalogue, Destination destination) {
    final all = catalogue.postsIn(destination.id);
    final filtered = [
      for (final p in all)
        if (_category == null || p.category == _category) p,
    ];
    final sorts = [
      PostSort.newest,
      PostSort.topRated,
      if (canSortByPrice(filtered)) PostSort.cheapest,
    ];
    final sort = sorts.contains(_sort) ? _sort : PostSort.newest;
    final posts = sortPosts(filtered, sort);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _top(catalogue, destination)),
        if (all.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: 'place',
              title: 'No posts for ${destination.name} yet',
              message: 'Try another place for now.',
              actionLabel: 'See all places',
              onAction: () => context.push('/destinations'),
            ),
          )
        else ...[
          SliverPersistentHeader(
            pinned: true,
            delegate: _FilterBar(
              // Only offer filters that lead somewhere.
              counts: {
                for (final c in DiscoveryCategory.values)
                  if (all.any((p) => p.category == c))
                    c: all.where((p) => p.category == c).length,
              },
              total: all.length,
              selected: _category,
              onSelected: (c) => setState(() => _category = c),
              textScaler: MediaQuery.textScalerOf(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: pageMargin(context),
                right: pageMargin(context) - 6,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _category?.countLabel(posts.length) ??
                          postCountLabel(posts.length),
                      style: AppText.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  _SortMenu(
                    value: sort,
                    options: sorts,
                    onSelected: (s) => setState(() => _sort = s),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: posts.length,
            itemBuilder: (_, i) =>
                PostRow(key: ValueKey(posts[i].id), post: posts[i]),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 28 + MediaQuery.paddingOf(context).bottom),
          ),
        ],
      ],
    );
  }

  /// Name on the green band, with the cost card hanging off its lower edge.
  Widget _top(Catalogue catalogue, Destination destination) {
    final day = catalogue.dayCost(destination.id);
    final bed = catalogue.cheapestBed(destination.id)?.price;
    final card = day != null
        ? _DayCard(day)
        : bed != null
        ? _BedCard(bed)
        : null;
    final header = Band(
      color: AppColors.deep,
      art: ridgeArt(left: pageMargin(context) + 38, top: -10),
      padding: const EdgeInsets.only(top: 14, bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BandButton(
                icon: 'back',
                label: 'Back',
                onDeep: true,
                onPressed: _back,
              ),
              BandButton(
                icon: 'search',
                label: 'Search',
                onDeep: true,
                onPressed: () => context.push('/search'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: Text(
              destination.name,
              style: AppText.hero.copyWith(color: Colors.white),
            ),
          ),
          Text(
            '${destination.region}, India',
            style: AppText.body.copyWith(fontSize: 16, color: AppColors.onDeep),
          ),
        ],
      ),
    );
    if (card == null) return header;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 34,
              child: ColoredBox(color: AppColors.deep),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                pageMargin(context),
                0,
                pageMargin(context),
                12,
              ),
              child: card,
            ),
          ],
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(22),
  boxShadow: const [
    BoxShadow(color: Color(0x1F0E3F2D), offset: Offset(0, 8), blurRadius: 24),
  ],
);

/// What a day costs, split into its parts.
class _DayCard extends StatelessWidget {
  const _DayCard(this.day);

  final DayCost day;

  @override
  Widget build(BuildContext context) {
    final parts = [
      ('Bed', day.bed, AppColors.barBed),
      ('2 meals', day.meals, AppColors.barMeals),
      ('Ride', day.ride, AppColors.barRide),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CostLine(label: 'A day here, about', amount: day.total),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final (i, (_, amount, color)) in parts.indexed) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    flex: amount,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 22,
            runSpacing: 6,
            children: [
              for (final (label, amount, color) in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$label ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                                color: AppColors.textMuted,
                              ),
                            ),
                            TextSpan(text: '₹${formatIndian(amount)}'),
                          ],
                        ),
                        style: AppText.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Cheapest bed and ride, two mid-priced meals',
            style: AppText.caption.copyWith(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when too little is known for a whole day's cost.
class _BedCard extends StatelessWidget {
  const _BedCard(this.price);

  final Price price;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: _cardDecoration(),
    child: _CostLine(label: 'Beds from', amount: price.min),
  );
}

class _CostLine extends StatelessWidget {
  const _CostLine({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Expanded(
        child: Text(
          label,
          style: AppText.cardTitle.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        '₹${formatIndian(amount)}',
        style: AppText.hero.copyWith(
          fontSize: 34,
          height: 36 / 34,
          color: AppColors.primary,
        ),
      ),
    ],
  );
}

class _FilterBar extends SliverPersistentHeaderDelegate {
  _FilterBar({
    required this.counts,
    required this.total,
    required this.selected,
    required this.onSelected,
    required this.textScaler,
  });

  final Map<DiscoveryCategory, int> counts;
  final int total;
  final DiscoveryCategory? selected;
  final ValueChanged<DiscoveryCategory?> onSelected;
  final TextScaler textScaler;

  double get _extent => 20 + math.max(44, textScaler.scale(22));

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(
            bottom: BorderSide(
              color: overlaps ? AppColors.border : Colors.transparent,
            ),
          ),
        ),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: pageMargin(context) - 4,
            vertical: 10,
          ),
          children: [
            _chip('All $total', null),
            for (final MapEntry(key: c, value: n) in counts.entries)
              _chip('${c.group} $n', c),
          ],
        ),
      );

  Widget _chip(String label, DiscoveryCategory? value) {
    final active = value == selected;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: PillButton(
        label: label,
        selected: active,
        onTap: () => onSelected(value),
        background: active ? AppColors.deep : value?.tint ?? AppColors.track,
        foreground: active ? Colors.white : value?.color ?? AppColors.text,
      ),
    );
  }

  @override
  bool shouldRebuild(_FilterBar old) => true;
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({
    required this.value,
    required this.options,
    required this.onSelected,
  });

  final PostSort value;
  final List<PostSort> options;
  final ValueChanged<PostSort> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<PostSort>(
    tooltip: 'Sort posts',
    initialValue: value,
    onSelected: onSelected,
    color: AppColors.surface,
    position: PopupMenuPosition.under,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    itemBuilder: (_) => [
      for (final o in options)
        PopupMenuItem(
          value: o,
          child: Text(
            o.label,
            style: AppText.label.copyWith(
              color: o == value ? AppColors.primary : AppColors.text,
              fontWeight: o == value ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
    ],
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 6, 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Sort by: ',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextSpan(text: value.label),
              ],
            ),
            style: AppText.label,
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
        ],
      ),
    ),
  );
}
