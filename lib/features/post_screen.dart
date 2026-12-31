import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/cover.dart';
import '../widgets/post_card.dart';
import 'destination_screen.dart';

class PostScreen extends StatelessWidget {
  const PostScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: PageWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppIconButton(
                    icon: 'back',
                    label: 'Back',
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/'),
                  ),
                  SaveButton(postId: id),
                ],
              ),
            ),
            Expanded(
              child: CatalogueBuilder(
                builder: (context, catalogue) {
                  final post = catalogue.post(id);
                  final destination = post == null
                      ? null
                      : catalogue.destination(post.destinationId);
                  if (post == null || destination == null) {
                    return MessageView(
                      icon: 'search',
                      title: 'Post not found',
                      message: 'It may have been removed.',
                      actionLabel: 'Back to Explore',
                      onAction: () => context.go('/'),
                    );
                  }
                  return _PostBody(post: post, destination: destination);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PostBody extends StatelessWidget {
  const _PostBody({required this.post, required this.destination});

  final Discovery post;
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    const divider = Divider(height: 1, color: AppColors.cardBorder);
    return ListView(
      padding: EdgeInsets.only(
        bottom: 28 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _hero(),
        Padding(
          padding: const EdgeInsets.fromLTRB(kPageMargin, 18, kPageMargin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(post.title, style: AppText.display),
              const SizedBox(height: 8),
              LocationLine(
                '${destination.name}, ${destination.region}',
                size: 15,
              ),
              if (post.rating case final rating?) ...[
                const SizedBox(height: 14),
                RatingText(
                  rating,
                  trailing: post.reviewCount == 1
                      ? ' (1 review)'
                      : ' (${post.reviewCount} reviews)',
                  size: 17,
                  starSize: 24,
                ),
              ],
              if (post.price case final price?) ...[
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: price.amount),
                      TextSpan(
                        text: price.unit.suffix,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                  style: AppText.display.copyWith(color: AppColors.primary),
                ),
              ],
              const SizedBox(height: 18),
              divider,
              if (post.highlights.isNotEmpty) ...[_highlights(), divider],
              const SizedBox(height: 18),
              Text(
                post.description,
                style: AppText.body.copyWith(fontSize: 17, height: 25 / 17),
              ),
              if (post.hasContact) ...[
                const SizedBox(height: 18),
                TintButton(
                  label: 'Contact',
                  icon: 'phone',
                  onPressed: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          "This is a sample post, so there's no number yet.",
                        ),
                      ),
                    ),
                ),
              ],
              const SizedBox(height: 22),
              _author(),
              const SizedBox(height: 18),
              divider,
              _helpful(context),
              divider,
            ],
          ),
        ),
      ],
    );
  }

  Widget _hero() => SizedBox(
    height: 238,
    child: Stack(
      children: [
        Positioned.fill(
          bottom: 22,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
            ),
            child: Cover(destination: destination, seed: post.id.hashCode % 97),
          ),
        ),
        Positioned(
          left: 24,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: AppColors.background, width: 2),
            ),
            child: Text(
              post.category.label,
              style: AppText.section.copyWith(
                height: 22 / 17,
                color: AppColors.onTint,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _highlights() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, h) in post.highlights.indexed) ...[
            if (i > 0)
              const VerticalDivider(width: 1, color: AppColors.cardBorder),
            Expanded(
              child: Column(
                children: [
                  AppIcon(h.icon, size: 27),
                  const SizedBox(height: 5),
                  Text(
                    h.label,
                    textAlign: TextAlign.center,
                    style: AppText.label.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _author() => Row(
    children: [
      AuthorAvatar(post.author, size: 41),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shared by ${post.author}', style: AppText.label),
            const SizedBox(height: 2),
            Text(
              'Visited: ${monthYear(post.visitedAt)}',
              style: AppText.label.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.textSoft,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _helpful(BuildContext context) {
    void vote() => requireAccount(context, action: 'vote on posts');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Was this helpful?',
              style: AppText.label.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                AppIconButton(
                  icon: 'thumb_up',
                  label: 'Helpful',
                  size: 22,
                  onPressed: vote,
                ),
                Text(
                  '${post.helpfulCount}',
                  semanticsLabel: '${post.helpfulCount} found this helpful',
                  style: AppText.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                AppIconButton(
                  icon: 'thumb_down',
                  label: 'Not helpful',
                  size: 22,
                  onPressed: vote,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
