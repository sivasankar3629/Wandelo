import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../widgets/common.dart';
import '../widgets/destination_row.dart';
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
              builder: (context, catalogue) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: kPageMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Popular destinations', style: AppText.section),
                    const SizedBox(height: 14),
                    DestinationList(
                      catalogue: catalogue,
                      destinations: catalogue.popular,
                    ),
                  ],
                ),
              ),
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
