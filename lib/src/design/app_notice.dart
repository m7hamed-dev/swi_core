import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/design/app_tone.dart';
import 'package:swi_core/src/widgets/status_label.dart';

/// A word of advice inside a page, that stays: old data shown while offline,
/// a step still missing, a form that was refused.
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.message,
    this.title,
    this.tone = AppTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final AppTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final color = tone.color(tokens);
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.container(color),
          borderRadius: AppRadii.controlAll,
          border: Border.all(color: color.withValues(alpha: .22)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md),
          child: Row(
            spacing: AppSpacing.sm + 2.0,
            children: [
              Icon(icon ?? tone.icon, size: AppIconSize.medium, color: color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) Text(title!, style: AppTypography.titleSmall.copyWith(color: tokens.text)),
                    Text(message, style: AppTypography.bodySmall.copyWith(color: title == null ? tokens.text : tokens.textMuted)),
                  ],
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: StatusLabel.readable(color, Theme.of(context).brightness),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  ),
                  child: Text(actionLabel!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
