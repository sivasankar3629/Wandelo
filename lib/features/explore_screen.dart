import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/common.dart';
import '../widgets/cover.dart';
import '../widgets/search_pill.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PageWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 32, bottom: 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kPageMargin),
              child: Column(
                children: [
                  SvgPicture.asset(
                    'assets/icons/mark.svg',
                    width: 194,
                    height: 75,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Wandelo',
                    style: AppText.section.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Travel Smarter',
                    textAlign: TextAlign.center,
                    style: AppText.display,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Real travel experiences, budget finds and hidden '
                    'gems, shared by travellers.',
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 28),
                  SearchPill(onTap: () => context.push('/search')),
                ],
              ),
            ),
            const SizedBox(height: 40),
            CatalogueBuilder(
              builder: (context, catalogue) =>
                  _PopularDestinations(catalogue: catalogue),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Not sure where to go?', style: AppText.body),
                TextButton(
                  onPressed: () => context.push('/destinations'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.link,
                    minimumSize: const Size(48, 48),
                    textStyle: AppText.body.copyWith(
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.link,
                    ),
                  ),
                  child: const Text('Explore destinations'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _PopularDestinations extends StatelessWidget {
  const _PopularDestinations({required this.catalogue});

  final Catalogue catalogue;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: kPageMargin),
        child: Text('Popular destinations', style: AppText.section),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 184,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: kPageMargin),
          itemCount: catalogue.popular.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => SizedBox(
            width: 148,
            child: DestinationTile(
              destination: catalogue.popular[i],
              postCount: catalogue.postsIn(catalogue.popular[i].id).length,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Picture tile that opens a destination.
class DestinationTile extends StatelessWidget {
  const DestinationTile({
    super.key,
    required this.destination,
    required this.postCount,
  });

  final Destination destination;
  final int postCount;

  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    color: AppColors.tint,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Cover(destination: destination),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.4, 1],
              colors: [Color(0x000B1F17), Color(0xD90B1F17)],
            ),
          ),
        ),
        Positioned(
          left: 14,
          right: 10,
          bottom: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                destination.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitle.copyWith(color: Colors.white),
              ),
              Text(
                postCountLabel(postCount),
                style: AppText.caption.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => context.push('/destinations/${destination.id}'),
          ),
        ),
      ],
    ),
  );
}

String postCountLabel(int count) => switch (count) {
  0 => 'No posts yet',
  1 => '1 post',
  _ => '$count posts',
};
