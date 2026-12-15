import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';

/// A choice of views as separate capsules, the current one filled dark. They
/// scroll sideways when they do not fit, so a long name is never squeezed.
class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.floating = false,
    this.padding = EdgeInsets.zero,
    this.selectedColor,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Over a map, with a shadow to lift them off it.
  final bool floating;
  final EdgeInsetsGeometry padding;

  /// The current one's fill, with white text on it: the app's own colour, for
  /// a bar that should look like the rest of the app rather than dark.
  final Color? selectedColor;

  static const double height = 44.0;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(Theme.of(context).brightness);
    final selectedFill = selectedColor ?? tokens.text;
    final selectedText = selectedColor == null ? tokens.background : const Color(0xFFFFFFFF);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: padding,
      child: Row(
        spacing: 8.0,
        children: [
          for (final (index, tab) in tabs.indexed)
            Semantics(
              button: true,
              selected: index == selectedIndex,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  shadows: floating
                      ? [BoxShadow(color: tokens.shadow, blurRadius: 12.0, offset: const Offset(0, 4))]
                      : null,
                ),
                child: Material(
                  key: Key(tab),
                  color: index == selectedIndex ? selectedFill : tokens.surface,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: index == selectedIndex ? null : () => onSelected(index),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: height),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Center(
                          widthFactor: 1.0,
                          heightFactor: 1.0,
                          child: Text(
                            tab,
                            style: AppTypography.label.copyWith(
                              fontWeight: index == selectedIndex ? FontWeight.w600 : FontWeight.w500,
                              color: index == selectedIndex ? selectedText : tokens.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
