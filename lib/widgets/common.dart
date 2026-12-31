import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../state/providers.dart';
import 'app_icon.dart';

/// Keeps phone layouts readable on tablets and the web.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: child,
    ),
  );
}

/// Loads the catalogue once and handles waiting and failure the same way on
/// every screen.
class CatalogueBuilder extends ConsumerWidget {
  const CatalogueBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, Catalogue catalogue) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(catalogueProvider);
    if (state.value case final catalogue?) return builder(context, catalogue);
    if (state.hasError) {
      return MessageView(
        icon: 'search',
        title: "Couldn't load destinations",
        message: 'Check your connection and try again.',
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(catalogueProvider),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Centred message for empty, missing and failed states.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(kPageMargin),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.tint,
              shape: BoxShape.circle,
            ),
            child: AppIcon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: AppText.section),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.textMuted),
            ),
          ),
          if (actionLabel case final label?) ...[
            const SizedBox(height: 20),
            TintButton(label: label, onPressed: onAction),
          ],
        ],
      ),
    ),
  );
}

/// The soft green button used for Contact in the design.
class TintButton extends StatelessWidget {
  const TintButton({super.key, required this.label, this.icon, this.onPressed});

  final String label;
  final String? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.tint,
      foregroundColor: AppColors.onTint,
      minimumSize: const Size(48, 54),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      textStyle: AppText.cardTitle,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon case final name?) ...[
          AppIcon(name, size: 24, color: AppColors.primary),
          const SizedBox(width: 11),
        ],
        Flexible(child: Text(label)),
      ],
    ),
  );
}

/// The single gate in front of anything that needs an account. Browsing,
/// searching and saving never call this. Replace the body once the sign-in
/// approach is decided.
Future<void> requireAccount(BuildContext context, {required String action}) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(kPageMargin, 4, kPageMargin, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('You need an account to $action', style: AppText.section),
              const SizedBox(height: 8),
              Text(
                "Sign-in isn't ready yet. Searching, browsing and saving "
                'work without one.',
                style: AppText.body.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              TintButton(
                label: 'Keep exploring',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
