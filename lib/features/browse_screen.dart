import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_icon.dart';
import '../widgets/band.dart';
import '../widgets/common.dart';
import '../widgets/post_row.dart';

/// Every post of one kind across all destinations, for people who know what
/// they need or can spend, but not where.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key, required this.category});

  final DiscoveryCategory category;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  /// Most the traveller would pay. Null is any price.
  int? _cap;

  DiscoveryCategory get _category => widget.category;

  @override
  Widget build(BuildContext context) => BandScaffold(
    color: _category.tint,
    body: CatalogueBuilder(
      builder: (context, catalogue) {
        final all = catalogue.postsOf(_category);
        final byPrice = canSortByPrice(all);
        final sort = byPrice
            ? PostSort.cheapest
            : all.any((p) => p.rating != null)
            ? PostSort.topRated
            : PostSort.mostHelpful;
        final caps = byPrice
            ? priceCaps([for (final p in all) p.price!.min])
            : const <int>[];
        final cap = _cap;
        final posts = sortPosts([
          for (final p in all)
            if (cap == null || p.price!.min <= cap) p,
        ], sort);
        return ListView(
          padding: EdgeInsets.only(
            bottom: 28 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _header(sort),
            Padding(
              padding: EdgeInsets.fromLTRB(
                pageMargin(context),
                20,
                pageMargin(context),
                12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (caps.isNotEmpty) ...[
                    _limits(caps, all.first.price!.unit),
                    const SizedBox(height: 18),
                  ],
                  Text(
                    _category.countLabel(posts.length),
                    style: AppText.body.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            for (final post in posts)
              PostRow(
                key: ValueKey(post.id),
                post: post,
                place: catalogue.destination(post.destinationId)?.name ?? '',
              ),
          ],
        );
      },
    ),
  );

  Widget _header(PostSort sort) => Band(
    color: _category.tint,
    art: Positioned(
      right: pageMargin(context) - 14,
      top: 6,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: 0.16,
          child: AppIcon(_category.icon, size: 132, color: _category.color),
        ),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BandButton(
          icon: 'back',
          label: 'Back',
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            _category.group,
            style: AppText.hero.copyWith(color: _category.color),
          ),
        ),
        const SizedBox(height: 2),
        Text(switch (sort) {
          PostSort.cheapest => 'Cheapest first, across all places',
          PostSort.topRated => 'Best rated first, across all places',
          _ => 'Most helpful first, across all places',
        }, style: AppText.body.copyWith(fontSize: 16, color: _category.color)),
      ],
    ),
  );

  Widget _limits(List<int> caps, PriceUnit unit) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text("Most you'd pay for ${unit.label}", style: AppText.cardTitle),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.track,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            for (final cap in [...caps, null])
              Expanded(
                child: PillButton(
                  label: cap == null ? 'Any' : '₹${formatIndian(cap)}',
                  selected: cap == _cap,
                  onTap: () => setState(() => _cap = cap),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  background: cap == _cap ? Colors.white : AppColors.track,
                  foreground: cap == _cap ? AppColors.deep : AppColors.textSoft,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
