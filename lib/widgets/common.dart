import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../state/providers.dart';
import 'app_icon.dart';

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

/// Rounded choice used for tabs and price limits.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: background,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: padding,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The soft green button for secondary actions.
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
