import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_icon.dart';
import '../widgets/band.dart';
import '../widgets/common.dart';
import '../widgets/search_pill.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) => BandScaffold(
    color: AppColors.deep,
    body: ListView(
      padding: EdgeInsets.only(
        bottom: 28 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _header(context),
        const SizedBox(height: 26),
        CatalogueBuilder(
          builder: (context, catalogue) => Padding(
            padding: EdgeInsets.symmetric(horizontal: pageMargin(context)),
            child: _content(context, catalogue),
          ),
        ),
      ],
    ),
  );

  Widget _header(BuildContext context) => Band(
    color: AppColors.deep,
    art: ridgeArt(left: pageMargin(context) + 74, top: -14),
    padding: const EdgeInsets.only(top: 22, bottom: 30),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: AppIcon('mark_small', size: 48, height: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Wandelo',
                style: AppText.cardTitle.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 56),
        Semantics(
          header: true,
          child: Text(
            'Where are\nyou going?',
            style: AppText.hero.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 18),
        SearchPill(onTap: () => context.push('/search')),
      ],
    ),
  );

  Widget _content(BuildContext context, Catalogue catalogue) {
    final beds = [
      for (final d in catalogue.destinations)
        if (catalogue.cheapestBed(d.id) case final bed?) (place: d, bed: bed),
    ]..sort((a, b) => a.bed.price!.min.compareTo(b.bed.price!.min));
    final tips = sortPosts(
      catalogue.postsOf(DiscoveryCategory.tip),
      PostSort.mostHelpful,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What do you need?', style: AppText.section),
        const SizedBox(height: 14),
        _CategoryGrid(catalogue: catalogue),
        if (beds.isNotEmpty) ...[
          const SizedBox(height: 32),
          const Text('Cheapest bed in each place', style: AppText.section),
          const SizedBox(height: 14),
          for (final (:place, :bed) in beds)
            _BedBar(
              place: place,
              bed: bed,
              share: bed.price!.min / beds.last.bed.price!.min,
            ),
        ],
        TextButton(
          onPressed: () => context.push('/destinations'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            textStyle: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
          child: Text('See all ${catalogue.destinations.length} places'),
        ),
        if (tips.firstOrNull case final tip?) ...[
          const SizedBox(height: 12),
          _TipCard(
            tip: tip,
            place: catalogue.destination(tip.destinationId)?.name,
          ),
        ],
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.catalogue});

  final Catalogue catalogue;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final categories = [
      for (final c in DiscoveryCategory.values)
        if (catalogue.postsOf(c).isNotEmpty) c,
    ];
    return LayoutBuilder(
      builder: (context, box) => GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // Two across when large text would not fit in three.
          crossAxisCount: box.maxWidth / scaler.scale(1) < 250 ? 2 : 3,
          mainAxisExtent: 70 + scaler.scale(28),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: categories.length,
        itemBuilder: (_, i) =>
            _tile(context, categories[i], catalogue.postsOf(categories[i])),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    DiscoveryCategory category,
    List<Discovery> posts,
  ) => Semantics(
    button: true,
    label: '${category.group}, ${postCount(posts.length)}',
    excludeSemantics: true,
    child: Material(
      color: category.tint,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/browse/${category.name}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppIcon(category.icon, size: 30, color: category.color),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category.group,
                      maxLines: 1,
                      style: AppText.cardTitle.copyWith(color: category.color),
                    ),
                  ),
                  Text(
                    '${posts.length}',
                    style: AppText.label.copyWith(color: category.color),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  static String postCount(int n) => n == 1 ? '1 post' : '$n posts';
}

/// One place's cheapest bed, with a bar so prices compare at a glance.
class _BedBar extends StatelessWidget {
  const _BedBar({required this.place, required this.bed, required this.share});

  final Destination place;
  final Discovery bed;

  /// Price as a share of the dearest place shown, 0 to 1.
  final double share;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push('/destinations/${place.id}'),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 11, bottom: 12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: place.name),
                        TextSpan(
                          text: '  ${bed.title}',
                          style: AppText.label.copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(fontSize: 17),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '₹${formatIndian(bed.price!.min)}',
                  style: AppText.price.copyWith(
                    fontSize: 21,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 7,
                color: AppColors.track,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: share,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.barBed,
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip, required this.place});

  final Discovery tip;
  final String? place;

  @override
  Widget build(BuildContext context) {
    final color = tip.category.color;
    final small = AppText.label.copyWith(color: color);
    return Material(
      color: tip.category.tint,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/post/${tip.id}'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(tip.category.icon, size: 30, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (place case final place?)
                      Text('Going to $place?', style: small),
                    Text(
                      tip.title,
                      style: AppText.section.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(tip.summary, style: AppText.body),
                    const SizedBox(height: 8),
                    Text(
                      "${tip.author}'s tip helped "
                      '${tip.helpfulCount} travellers',
                      style: small,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
