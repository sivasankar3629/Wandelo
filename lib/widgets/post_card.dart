import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import 'app_icon.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.location});

  final Discovery post;

  /// Shown on lists that mix destinations, such as Saved.
  final String? location;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D3B3D30),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            InkWell(
              onTap: () => context.push('/post/${post.id}'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIcon(
                      post.category.icon,
                      size: 28,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _Summary(post: post, location: location),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: SaveButton(postId: post.id, size: 21),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.post, this.location});

  final Discovery post;
  final String? location;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        // Keeps long titles clear of the bookmark.
        padding: const EdgeInsets.only(right: 32),
        child: Text(
          post.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.cardTitle,
        ),
      ),
      const SizedBox(height: 4),
      if (post.price case final price?)
        PriceText(price, size: 15)
      else
        Text(
          post.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.label.copyWith(
            color: AppColors.textSoft,
            fontWeight: FontWeight.w400,
          ),
        ),
      const SizedBox(height: 8),
      Row(
        children: [
          AuthorAvatar(post.author, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: post.author,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: location == null
                        ? ' • ${timeAgo(post.postedAt, DateTime.now())}'
                        : ' • $location',
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: AppColors.textSoft),
            ),
          ),
          const SizedBox(width: 8),
          if (post.rating case final rating?)
            RatingText(rating, trailing: ' (${post.reviewCount})')
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon('thumb_up', size: 15),
                const SizedBox(width: 4),
                Text(
                  '${post.helpfulCount}',
                  semanticsLabel: '${post.helpfulCount} found this helpful',
                  style: AppText.caption.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

/// Bookmark toggle. Works without an account.
class SaveButton extends ConsumerWidget {
  const SaveButton({super.key, required this.postId, this.size = 24});

  final String postId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      savedPostsProvider.select((ids) => ids.contains(postId)),
    );
    return AppIconButton(
      icon: saved ? 'bookmark_filled' : 'bookmark',
      label: saved ? 'Remove from saved' : 'Save',
      size: size,
      onPressed: () => ref.read(savedPostsProvider.notifier).toggle(postId),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText(this.price, {super.key, required this.size});

  final Price price;
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: price.amount,
          style: const TextStyle(color: AppColors.primary),
        ),
        TextSpan(text: price.unit.suffix),
      ],
    ),
    style: AppText.label.copyWith(fontSize: size, height: 21 / 15),
  );
}

class RatingText extends StatelessWidget {
  const RatingText(
    this.rating, {
    super.key,
    required this.trailing,
    this.size = 12,
    this.starSize = 17,
  });

  final double rating;
  final String trailing;
  final double size;
  final double starSize;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon('star', size: starSize),
      SizedBox(width: size / 3),
      Flexible(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: rating.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: trailing),
            ],
          ),
          semanticsLabel: 'Rated ${rating.toStringAsFixed(1)}$trailing',
          style: AppText.caption.copyWith(fontSize: size),
        ),
      ),
    ],
  );
}

/// Initials on a colour that is stable per person.
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar(this.name, {super.key, required this.size});

  final String name;
  final double size;

  static const _colours = [
    Color(0xFF1B573E),
    Color(0xFF8A5A2B),
    Color(0xFF3E5F8A),
    Color(0xFF7A4660),
    Color(0xFF4E6B2F),
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      radius: size / 2,
      backgroundColor:
          _colours[name.codeUnits.fold(0, (a, b) => a + b) % _colours.length],
      child: Text(
        name.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: size * 0.46,
          height: 1,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ),
  );
}
