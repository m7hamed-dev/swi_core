import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_icons.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_button.dart';
import 'package:swi_core/src/design/app_illustration.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/network/failure_kind.dart';

/// How much room a state has.
enum AppStateSize {
  /// A page or a list of its own.
  page,

  /// A card or a section among others.
  section,

  /// One line, where there is no height for a drawing.
  line,
}

/// Loading aside, everything a screen says in place of its content: nothing
/// yet, nothing found, no internet, no permission, an error, a success. The
/// same drawing style, the same order (what, why, what to do) and the same
/// button in both apps.
///
/// The words come from the app, already translated.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon = AppIcons.refresh,
    this.onAction,
    this.actionLoading = false,
    this.secondaryLabel,
    this.onSecondary,
    this.action,
    this.glyph,
    this.size = AppStateSize.page,
  });

  final AppStateKind kind;

  /// What happened, in a few words.
  final String title;

  /// Why, or what would fill the space.
  final String? message;

  /// The way out. No button without both a label and an [onAction].
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool actionLoading;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// In place of the buttons above, for a caller with its own.
  final Widget? action;

  /// What the list would hold; see [AppIllustration.glyph].
  final IconData? glyph;
  final AppStateSize size;

  static const double _maxWidth = 360.0;

  @override
  Widget build(BuildContext context) => size == AppStateSize.line ? _line(context) : _full(context);

  Widget _line(BuildContext context) {
    final tokens = context.appTokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Icon(glyph ?? kind.tone.icon, size: AppIconSize.medium, color: kind.tone.color(tokens)),
            Flexible(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleSmall.copyWith(color: tokens.textMuted),
              ),
            ),
            ?action,
            if (action == null && actionLabel != null && onAction != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }

  Widget _full(BuildContext context) {
    final tokens = context.appTokens;
    final page = size == AppStateSize.page;
    final hasAction = actionLabel != null && onAction != null;
    final hasSecondary = secondaryLabel != null && onSecondary != null;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: page ? AppSpacing.xl : AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIllustration(kind, glyph: glyph, height: page ? 132.0 : 96.0),
                SizedBox(height: page ? AppSpacing.xl : AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: (page ? AppTypography.titleLarge : AppTypography.title).copyWith(color: tokens.text),
                ),
                if (message != null && message!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(color: tokens.textMuted),
                  ),
                ],
                if (action != null || hasAction || hasSecondary) SizedBox(height: page ? AppSpacing.xl : AppSpacing.lg),
                ?action,
                if (action == null && (hasAction || hasSecondary))
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      if (hasAction)
                        AppButton(
                          label: actionLabel!,
                          icon: actionIcon,
                          loading: actionLoading,
                          compact: !page,
                          kind: AppButtonKind.tonal,
                          onPressed: onAction,
                        ),
                      if (hasSecondary)
                        AppButton(
                          label: secondaryLabel!,
                          compact: !page,
                          kind: AppButtonKind.outline,
                          onPressed: onSecondary,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawing for each way a call fails.
extension FailureKindState on FailureKind {
  AppStateKind get stateKind => switch (this) {
    FailureKind.offline => AppStateKind.offline,
    FailureKind.timeout || FailureKind.connection => AppStateKind.timeout,
    FailureKind.validation => AppStateKind.warning,
    FailureKind.unauthorized => AppStateKind.sessionExpired,
    FailureKind.forbidden => AppStateKind.forbidden,
    FailureKind.notFound => AppStateKind.notFound,
    FailureKind.server => AppStateKind.serverError,
    FailureKind.unknown => AppStateKind.error,
  };
}

/// Fades from one state of a screen to the next: skeleton, content, error.
/// Give each its own key.
class AppStateSwitcher extends StatelessWidget {
  const AppStateSwitcher({super.key, required this.child, this.alignment = AlignmentDirectional.topStart});

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.medium),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      layoutBuilder: (current, previous) => Stack(alignment: alignment, children: [...previous, ?current]),
      child: child,
    );
  }
}
