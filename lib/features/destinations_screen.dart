import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import 'explore_screen.dart';

/// Every destination, for people who don't have one in mind.
class DestinationsScreen extends StatelessWidget {
  const DestinationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PageWidth(
        child: CatalogueBuilder(
          builder: (context, catalogue) => CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, kPageMargin, 20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconButton(
                        icon: 'back',
                        label: 'Back',
                        onPressed: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 12, top: 8),
                        child: Text(
                          'Explore destinations',
                          style: AppText.display,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  kPageMargin,
                  0,
                  kPageMargin,
                  28,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 190,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: catalogue.destinations.length,
                  itemBuilder: (_, i) {
                    final destination = catalogue.destinations[i];
                    return DestinationTile(
                      destination: destination,
                      postCount: catalogue.postsIn(destination.id).length,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
