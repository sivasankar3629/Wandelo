import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../widgets/band.dart';
import '../widgets/common.dart';
import '../widgets/destination_row.dart';

/// Every destination, for people who don't have one in mind.
class DestinationsScreen extends StatelessWidget {
  const DestinationsScreen({super.key});

  @override
  Widget build(BuildContext context) => BandScaffold(
    color: AppColors.deep,
    body: CatalogueBuilder(
      builder: (context, catalogue) => ListView(
        padding: EdgeInsets.only(
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Band(
            color: AppColors.deep,
            art: ridgeArt(left: pageMargin(context) + 38, top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BandButton(
                  icon: 'back',
                  label: 'Back',
                  onDeep: true,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/'),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    'All places',
                    style: AppText.hero.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (final d in catalogue.destinations)
            DestinationRow(
              destination: d,
              catalogue: catalogue,
              onTap: () => context.push('/destinations/${d.id}'),
            ),
        ],
      ),
    ),
  );
}
