import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_icon.dart';
import '../widgets/band.dart';
import '../widgets/common.dart';
import '../widgets/post_row.dart';

class PostScreen extends ConsumerWidget {
  const PostScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(catalogueProvider).value?.post(id);
    return BandScaffold(
      color: post?.category.tint ?? AppColors.background,
      bottomBar: post != null && post.hasContact ? const _ContactBar() : null,
      body: CatalogueBuilder(
        builder: (context, catalogue) {
          final destination = catalogue.destination(post?.destinationId ?? '');
          if (post == null || destination == null) {
            return MessageView(
              icon: 'search',
              title: 'Post not found',
              message: 'It may have been removed.',
              actionLabel: 'Back to Explore',
              onAction: () => context.go('/'),
            );
          }
          return _PostBody(
            post: post,
            destination: destination,
            peers: catalogue.pricePeers(post),
          );
        },
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  const _PostBody({
    required this.post,
    required this.destination,
    required this.peers,
  });

  final Discovery post;
  final Destination destination;

  /// Comparable posts including this one, cheapest first.
  final List<Discovery> peers;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.only(bottom: 28 + MediaQuery.paddingOf(context).bottom),
    children: [
      _header(context),
      Padding(
        padding: EdgeInsets.fromLTRB(
          pageMargin(context),
          22,
          pageMargin(context),
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (post.price case final price?) ...[
              _price(price),
              const SizedBox(height: 24),
            ],
            if (post.highlights.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final h in post.highlights) _highlight(h)],
              ),
              const SizedBox(height: 22),
            ],
            _story(),
          ],
        ),
      ),
    ],
  );

  Widget _header(BuildContext context) {
    final color = post.category.color;
    return Band(
      color: post.category.tint,
      art: Positioned(
        right: pageMargin(context) - 14,
        top: -14,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: 0.16,
            child: AppIcon(post.category.icon, size: 124, color: color),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BandButton(
            icon: 'back',
            label: 'Back',
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          const SizedBox(height: 22),
          Text(
            post.category == DiscoveryCategory.tip
                ? 'Tip for ${destination.name}'
                : '${post.category.label} in ${destination.name}',
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              post.title,
              style: AppText.display.copyWith(color: color),
            ),
          ),
          if (post.rating case final rating?) ...[
            const SizedBox(height: 10),
            RatingText(
              rating,
              trailing: post.reviewCount == 1
                  ? ' from 1 review'
                  : ' from ${post.reviewCount} reviews',
              size: 16,
              color: AppColors.textSoft,
            ),
          ],
        ],
      ),
    );
  }

  Widget _price(Price price) {
    final low = peers.first.price!.min;
    final high = peers.last.price!.min;
    // Two posts are too few to call a price cheap or dear.
    final comparable = peers.length > 2 && high > low;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: price.amount),
              TextSpan(
                text: '  ${price.unit.label}',
                style: AppText.body.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          style: AppText.hero.copyWith(fontSize: 44, height: 1),
        ),
        if (comparable) ...[
          const SizedBox(height: 4),
          Text(
            price.min == low
                ? 'The cheapest of ${_kinds()} in ${destination.name}'
                : price.min == high
                ? 'The most expensive of ${_kinds()} in ${destination.name}'
                : 'Mid-priced for ${destination.name}',
            style: AppText.body.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          _PriceScale(
            share: (price.min - low) / (high - low),
            label: 'This one',
            cheapest: peers.first,
            dearest: peers.last,
          ),
        ],
      ],
    );
  }

  String _kinds() => post.category.countLabel(peers.length);

  Widget _highlight(Highlight h) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    padding: const EdgeInsets.fromLTRB(13, 8, 15, 8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(h.icon, size: 22, color: post.category.color),
        const SizedBox(width: 9),
        Text(
          h.label,
          style: AppText.body.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );

  Widget _story() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          post.description,
          style: AppText.body.copyWith(
            fontSize: 18,
            height: 27 / 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            AuthorAvatar(post.author, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shared by ${post.author}',
                    style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Visited ${monthYear(post.visitedAt)}',
                    style: AppText.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 14),
        // Read-only: voting needs a login.
        Row(
          children: [
            const AppIcon('thumb_up', size: 21, color: AppColors.primary),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Helped ${post.helpfulCount} travellers',
                style: AppText.body.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Where a price sits between the cheapest and dearest alternatives.
class _PriceScale extends StatelessWidget {
  const _PriceScale({
    required this.share,
    required this.label,
    required this.cheapest,
    required this.dearest,
  });

  /// 0 at the cheapest, 1 at the dearest.
  final double share;
  final String label;
  final Discovery cheapest;
  final Discovery dearest;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: CustomSingleChildLayout(
          delegate: _AtShare(
            share,
            height: MediaQuery.textScalerOf(context).scale(20),
          ),
          child: Text(
            label,
            style: AppText.label.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      const SizedBox(height: 4),
      SizedBox(
        height: 28,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: const LinearGradient(
                  colors: [Color(0xFFBFDFC9), AppColors.barBed],
                ),
              ),
            ),
            CustomSingleChildLayout(
              delegate: _AtShare(share, height: 28),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x590E3F2D),
                      offset: Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _end(cheapest, TextAlign.start)),
          const SizedBox(width: 16),
          Expanded(child: _end(dearest, TextAlign.end)),
        ],
      ),
    ],
  );

  Widget _end(Discovery post, TextAlign align) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '₹${formatIndian(post.price!.min)}\n',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        TextSpan(text: post.title),
      ],
    ),
    textAlign: align,
    style: AppText.label.copyWith(
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    ),
  );
}

/// Centres the child on a share of the width, but keeps it inside the edges.
class _AtShare extends SingleChildLayoutDelegate {
  const _AtShare(this.share, {required this.height});

  final double share;
  final double height;

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, height);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (size.width * share - childSize.width / 2).clamp(
      0,
      size.width - childSize.width,
    ),
    (size.height - childSize.height) / 2,
  );

  @override
  bool shouldRelayout(_AtShare old) =>
      old.share != share || old.height != height;
}

/// Always in reach, because contacting the owner is the point of the page.
class _ContactBar extends StatelessWidget {
  const _ContactBar();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: pageMargin(context),
          vertical: 12,
        ),
        child: FilledButton(
          onPressed: () => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  "This is a sample post, so there's no number yet.",
                ),
              ),
            ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.deep,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            textStyle: AppText.cardTitle.copyWith(fontSize: 17),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon('phone', size: 22, color: AppColors.sun),
              SizedBox(width: 10),
              Text('Contact'),
            ],
          ),
        ),
      ),
    ),
  );
}
