import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import 'theme.dart';

/// Tab screens plus the bottom navigation.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _tab(0, 'Explore', 'nav_search'),
              _tab(1, 'Saved', 'nav_bookmark'),
              _add(context),
              _tab(2, 'Profile', 'profile'),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _tab(int index, String label, String icon) {
    final active = shell.currentIndex == index;
    final color = active ? AppColors.primary : AppColors.text;
    return _slot(
      Semantics(
        selected: active,
        button: true,
        child: InkResponse(
          radius: 44,
          // Tapping the current tab goes back to its first screen.
          onTap: () => shell.goBranch(index, initialLocation: active),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(icon, color: color),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: AppText.caption.copyWith(
                    height: 16 / 12,
                    color: color,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _add(BuildContext context) => _slot(
    Center(
      heightFactor: 1,
      child: IconButton.filled(
        tooltip: 'Add a discovery',
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(backgroundColor: AppColors.primary),
        onPressed: () => requireAccount(context, action: 'add a discovery'),
        icon: const AppIcon('plus'),
      ),
    ),
  );

  Widget _slot(Widget child) => Flexible(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
