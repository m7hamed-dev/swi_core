import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_icons.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// The words above a form's field.
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.text, {super.key});

  final String text;

  static TextStyle style(AppTokens tokens) => AppTypography.fieldLabel.copyWith(color: tokens.text);

  @override
  Widget build(BuildContext context) => Text(text, style: style(context.appTokens));
}

/// A field that is picked rather than typed: a list, a date, a file. The same
/// box as the theme's text inputs, so a form's fields read as one set.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.text,
    required this.onTap,
    this.label,
    this.isPlaceholder = false,
    this.hasError = false,
    this.trailing,
  });

  /// What was picked, or what to pick.
  final String text;
  final VoidCallback? onTap;

  /// Above the box; none when what is around it names it already.
  final String? label;

  /// [text] is an invitation, not an answer.
  final bool isPlaceholder;
  final bool hasError;

  /// In place of the arrow.
  final Widget? trailing;

  static const double height = 50.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final isDark = identical(tokens, AppTokens.dark);
    final box = Material(
      color: isDark ? tokens.surfaceAlt : tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.controlAll,
        side: BorderSide(color: hasError ? tokens.error : tokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: AppSpacing.sm),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.fieldText.copyWith(color: isPlaceholder ? tokens.textMuted : tokens.text),
                  ),
                ),
                trailing ?? Icon(AppIcons.chevronDown, size: AppIconSize.medium, color: tokens.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
    if (label == null) return box;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [AppFieldLabel(label!), box],
    );
  }
}
