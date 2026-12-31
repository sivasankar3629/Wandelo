import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../state/providers.dart';
import '../widgets/common.dart';
import '../widgets/post_card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(savedPostsProvider);
    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: CatalogueBuilder(
            builder: (context, catalogue) {
              final posts = [for (final id in ids) ?catalogue.post(id)];
              if (posts.isEmpty) {
                return MessageView(
                  icon: 'nav_bookmark',
                  title: 'Nothing saved yet',
                  message:
                      'Tap the bookmark on any post to keep it here, '
                      'on this device.',
                  actionLabel: 'Explore',
                  onAction: () => context.go('/'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  kPageMargin,
                  28,
                  kPageMargin,
                  28,
                ),
                itemCount: posts.length + 1,
                separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 20 : 14),
                itemBuilder: (_, i) {
                  if (i == 0) {
                    return const Text('Saved', style: AppText.display);
                  }
                  final post = posts[i - 1];
                  return PostCard(
                    key: ValueKey(post.id),
                    post: post,
                    location: catalogue.destination(post.destinationId)?.name,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
