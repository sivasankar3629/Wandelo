import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/destination_search.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/cover.dart';
import '../widgets/search_pill.dart';
import 'explore_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initialQuery.length,
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Destination destination) {
    ref.read(recentDestinationsProvider.notifier).add(destination.id);
    context.go('/destinations/${destination.id}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PageWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, kPageMargin, 8),
              child: Row(
                children: [
                  AppIconButton(
                    icon: 'back',
                    label: 'Back',
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: _field()),
                ],
              ),
            ),
            Expanded(
              child: CatalogueBuilder(
                builder: (context, catalogue) => ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (_, value, _) => _results(catalogue, value.text),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field() => DecoratedBox(
    decoration: SearchPill.decoration(focused: true),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: SearchPill.height),
      child: Row(
        children: [
          const SizedBox(width: 20),
          const AppIcon('search', size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              style: AppText.body.copyWith(fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: SearchPill.hint,
                hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onSubmitted: (text) {
                final all =
                    ref.read(catalogueProvider).value?.destinations ?? const [];
                final matches = searchDestinations(all, text);
                if (matches.isNotEmpty) _open(matches.first);
              },
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox(width: 20)
                : AppIconButton(
                    icon: 'clear',
                    label: 'Clear search',
                    size: 20,
                    onPressed: _controller.clear,
                  ),
          ),
        ],
      ),
    ),
  );

  Widget _results(Catalogue catalogue, String query) {
    Widget row(Destination d) => _DestinationRow(
      destination: d,
      postCount: catalogue.postsIn(d.id).length,
      onTap: () => _open(d),
    );

    if (query.trim().isNotEmpty) {
      final matches = searchDestinations(catalogue.destinations, query);
      if (matches.isNotEmpty) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [for (final d in matches) row(d)],
        );
      }
      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              kPageMargin,
              16,
              kPageMargin,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nothing for "${query.trim()}" yet',
                  style: AppText.section,
                ),
                const SizedBox(height: 4),
                Text(
                  'Check the spelling, or try one of these places.',
                  style: AppText.body.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          for (final d in catalogue.popular) row(d),
        ],
      );
    }

    final recentIds = ref.watch(recentDestinationsProvider);
    final recent = [for (final id in recentIds) ?catalogue.destination(id)];
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (recent.isNotEmpty) ...[
          _Heading(
            'Recent',
            trailing: TextButton(
              onPressed: ref.read(recentDestinationsProvider.notifier).clear,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textMuted,
                minimumSize: const Size(48, 48),
                textStyle: AppText.label,
              ),
              child: const Text('Clear'),
            ),
          ),
          for (final d in recent) row(d),
        ],
        const _Heading('Popular destinations'),
        for (final d in catalogue.popular)
          if (!recentIds.contains(d.id)) row(d),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: kPageMargin, right: 16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.section)),
          ?trailing,
        ],
      ),
    ),
  );
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.destination,
    required this.postCount,
    required this.onTap,
  });

  final Destination destination;
  final int postCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPageMargin, vertical: 9),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 52,
              child: Cover(destination: destination),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(destination.name, style: AppText.cardTitle),
                const SizedBox(height: 2),
                Text(
                  destination.region,
                  style: AppText.caption.copyWith(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            postCountLabel(postCount),
            style: AppText.caption.copyWith(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );
}
