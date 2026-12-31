import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import 'app_icon.dart';

/// White card listing [destinations]. Each row opens its destination.
class DestinationList extends StatelessWidget {
  const DestinationList({
    super.key,
    required this.catalogue,
    required this.destinations,
  });

  final Catalogue catalogue;
  final List<Destination> destinations;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.cardBorder),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, d) in destinations.indexed) ...[
          if (i > 0)
            const Divider(height: 1, indent: 72, color: AppColors.cardBorder),
          DestinationRow(
            destination: d,
            catalogue: catalogue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            onTap: () => context.push('/destinations/${d.id}'),
          ),
        ],
      ],
    ),
  );
}

/// A destination with what a budget traveller compares first: how much has
/// been shared about it, and the cheapest bed.
class DestinationRow extends StatelessWidget {
  const DestinationRow({
    super.key,
    required this.destination,
    required this.catalogue,
    required this.padding,
    required this.onTap,
  });

  final Destination destination;
  final Catalogue catalogue;
  final EdgeInsets padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(
      fontSize: 13,
      height: 18 / 13,
      color: AppColors.textMuted,
    );
    final count = catalogue.postsIn(destination.id).length;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.tint,
                shape: BoxShape.circle,
              ),
              child: const AppIcon('pin', size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(destination.name, style: AppText.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    '${destination.region} • ${postCountLabel(count)}',
                    style: muted,
                  ),
                ],
              ),
            ),
            if (catalogue.cheapestStay(destination.id) case final price?) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Stays from', style: muted),
                  const SizedBox(height: 2),
                  Text(
                    '₹${formatIndian(price)}',
                    style: AppText.cardTitle.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String postCountLabel(int count) => switch (count) {
  0 => 'No posts yet',
  1 => '1 post',
  _ => '$count posts',
};
