import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/cover.dart';
import '../widgets/post_card.dart';
import '../widgets/search_pill.dart';
import 'explore_screen.dart';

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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: PageWidth(
        child: CatalogueBuilder(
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
            return _content(destination, catalogue.postsIn(destination.id));
          },
        ),
      ),
    ),
  );

  Widget _content(Destination destination, List<Discovery> all) {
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
        SliverToBoxAdapter(child: _header(destination, all.length)),
        if (all.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: 'place',
              title: 'No posts for ${destination.name} yet',
              message: 'Try another place for now.',
              actionLabel: 'Explore destinations',
              onAction: () => context.push('/destinations'),
            ),
          )
        else ...[
          SliverPersistentHeader(
            pinned: true,
            delegate: _FilterBar(
              // Only offer filters that lead somewhere.
              categories: [
                for (final c in DiscoveryCategory.values)
                  if (all.any((p) => p.category == c)) c,
              ],
              selected: _category,
              onSelected: (c) => setState(() => _category = c),
              textScaler: MediaQuery.textScalerOf(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: kPageMargin, right: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _category?.countLabel(posts.length) ??
                          postCountLabel(posts.length),
                      style: AppText.label.copyWith(color: AppColors.textMuted),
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
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              kPageMargin,
              4,
              kPageMargin,
              28 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.separated(
              itemCount: posts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) =>
                  PostCard(key: ValueKey(posts[i].id), post: posts[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _header(Destination destination, int postCount) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, kPageMargin, 0),
        child: Row(
          children: [
            AppIconButton(icon: 'back', label: 'Back', onPressed: _back),
            const SizedBox(width: 4),
            Expanded(
              child: SearchPill(
                text: destination.name,
                onTap: () => context.push(
                  Uri(
                    path: '/search',
                    queryParameters: {'q': destination.name},
                  ).toString(),
                ),
                onClear: () => context.push('/search'),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(kPageMargin, 24, kPageMargin, 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(destination.name, style: AppText.display),
                  const SizedBox(height: 4),
                  LocationLine('${destination.region}, India'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                postCountLabel(postCount),
                style: AppText.label.copyWith(
                  fontSize: 13,
                  color: AppColors.onTint,
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: kPageMargin),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(height: 163, child: Cover(destination: destination)),
        ),
      ),
      const SizedBox(height: 10),
    ],
  );
}

class LocationLine extends StatelessWidget {
  const LocationLine(this.text, {super.key, this.size = 13});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIcon('pin', size: size + 3),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: AppText.caption.copyWith(
            fontSize: size,
            color: AppColors.textSoft,
          ),
        ),
      ),
    ],
  );
}

class _FilterBar extends SliverPersistentHeaderDelegate {
  _FilterBar({
    required this.categories,
    required this.selected,
    required this.onSelected,
    required this.textScaler,
  });

  final List<DiscoveryCategory> categories;
  final DiscoveryCategory? selected;
  final ValueChanged<DiscoveryCategory?> onSelected;
  final TextScaler textScaler;

  double get _extent => 44 + textScaler.scale(16);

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
          padding: const EdgeInsets.symmetric(horizontal: kPageMargin - 2),
          children: [
            _chip('All', null),
            for (final c in categories) _chip(c.label, c),
          ],
        ),
      );

  Widget _chip(String label, DiscoveryCategory? value) {
    final active = value == selected;
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(value),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              constraints: const BoxConstraints(minWidth: 60),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),

              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                textAlign: TextAlign.center,
                label,
                style: AppText.label.copyWith(
                  height: 16 / 14,
                  color: active ? Colors.white : AppColors.text,
                ),
              ),
            ),
          ),
        ),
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
