import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import 'app_icon.dart';

/// A destination with what a budget traveller compares first: how much has
/// been shared about it, and the cheapest bed.
class DestinationRow extends StatelessWidget {
  const DestinationRow({
    super.key,
    required this.destination,
    required this.catalogue,
    required this.onTap,
  });

  final Destination destination;
  final Catalogue catalogue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.label.copyWith(
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    );
    final count = catalogue.postsIn(destination.id).length;
    final bed = catalogue.cheapestBed(destination.id)?.price;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: pageMargin(context),
          vertical: 11,
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DiscoveryCategory.stay.tint,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const AppIcon('pin', size: 22, color: AppColors.primary),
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
            if (bed != null) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Beds from', style: muted),
                  Text(
                    '₹${formatIndian(bed.min)}',
                    style: AppText.price.copyWith(color: AppColors.primary),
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
