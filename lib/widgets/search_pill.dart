import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// The large search button on Explore. It opens the search screen, which
/// draws its real text field with the same [decoration].
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.onTap});

  final VoidCallback onTap;

  static const height = 58.0;
  static const hint = 'Search a town or hill station';

  static BoxDecoration decoration({bool focused = false}) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(height / 2),
    border: focused ? Border.all(color: AppColors.primary, width: 1.5) : null,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: hint,
    excludeSemantics: true,
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(height / 2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(
                      fontSize: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.sun,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon('search', size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
