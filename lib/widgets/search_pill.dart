import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// The rounded search field from the design. It is a button on most screens
/// and only becomes a real text field on the search screen.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.onTap, this.text, this.onClear});

  final VoidCallback onTap;
  final String? text;
  final VoidCallback? onClear;

  static const height = 52.0;
  static const hint = 'Search destination...';

  static BoxDecoration decoration({bool focused = false}) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(height / 2),
    border: Border.all(color: focused ? AppColors.primary : AppColors.border),
  );

  @override
  Widget build(BuildContext context) {
    final value = text;
    return DecoratedBox(
      decoration: decoration(),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: value == null
                  ? 'Search destination'
                  : 'Search destination, $value',
              excludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(height / 2),
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: height - 2),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 22, right: 12),
                      child: Row(
                        children: [
                          const AppIcon('search', size: 20),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              value ?? hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: value == null
                                  ? AppText.body.copyWith(
                                      color: AppColors.textMuted,
                                    )
                                  : AppText.body.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onClear case final clear?)
            AppIconButton(
              icon: 'clear',
              label: 'Clear search',
              size: 20,
              onPressed: clear,
            ),
        ],
      ),
    );
  }
}
