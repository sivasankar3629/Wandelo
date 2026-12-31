import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import 'app_icon.dart';

/// A post in a list. Give [place] when the list spans several destinations;
/// the price then leads, since that is what such lists are ordered by.
class PostRow extends StatelessWidget {
  const PostRow({super.key, required this.post, this.place});

  final Discovery post;
  final String? place;

  @override
  Widget build(BuildContext context) {
    final price = post.price;
    final priceLeads = place != null && price != null;
    return InkWell(
      onTap: () => context.push('/post/${post.id}'),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: pageMargin(context)),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                if (priceLeads)
                  _PriceTile(price: price, category: post.category)
                else
                  CategoryTile(post.category),
                const SizedBox(width: 14),
                Expanded(child: _summary()),
                if (price != null && !priceLeads) ...[
                  const SizedBox(width: 10),
                  _trailingPrice(price),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary() {
    final muted = AppText.label.copyWith(
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(post.title, style: AppText.cardTitle),
        const SizedBox(height: 1),
        Text(
          // A tip is all advice, so it is shown in full.
          post.category == DiscoveryCategory.tip
              ? post.description
              : post.summary,
          maxLines: post.category == DiscoveryCategory.tip ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          style: muted,
        ),
        const SizedBox(height: 2),
        Wrap(
          spacing: 12,
          children: [
            if (place case final place?)
              _IconText(
                icon: const AppIcon('pin', size: 14, color: AppColors.primary),
                text: Text(place, style: muted),
              ),
            if (post.rating case final rating?)
              RatingText(rating, trailing: ' (${post.reviewCount})')
            else
              Text('Helped ${post.helpfulCount} travellers', style: muted),
          ],
        ),
      ],
    );
  }

  Widget _trailingPrice(Price price) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 92),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(price.amount, style: AppText.price),
          Text(
            price.unit.label,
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

/// The category's icon on its colour.
class CategoryTile extends StatelessWidget {
  const CategoryTile(this.category, {super.key});

  final DiscoveryCategory category;

  @override
  Widget build(BuildContext context) => Container(
    width: 50,
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: category.tint,
      borderRadius: BorderRadius.circular(15),
    ),
    child: AppIcon(category.icon, size: 26, color: category.color),
  );
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({required this.price, required this.category});

  final Price price;
  final DiscoveryCategory category;

  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    height: 70,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: category.tint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          Text(
            price.amount,
            style: AppText.price.copyWith(color: category.color),
          ),
          Text(
            price.unit.label,
            style: AppText.caption.copyWith(
              fontSize: 13,
              color: category.color,
            ),
          ),
        ],
      ),
    ),
  );
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.text});

  final Widget icon;
  final Widget text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 4),
      Flexible(child: text),
    ],
  );
}

class RatingText extends StatelessWidget {
  const RatingText(
    this.rating, {
    super.key,
    required this.trailing,
    this.size = 14,
    this.color = AppColors.textMuted,
  });

  final double rating;
  final String trailing;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => _IconText(
    icon: AppIcon('star', size: size + 2, color: AppColors.star),
    text: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: rating.toStringAsFixed(1),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          TextSpan(text: trailing),
        ],
      ),
      semanticsLabel: 'Rated ${rating.toStringAsFixed(1)}$trailing',
      style: AppText.label.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color,
      ),
    ),
  );
}

/// Initial on a colour that is stable per person.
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
          fontSize: size * 0.44,
          height: 1,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ),
  );
}
