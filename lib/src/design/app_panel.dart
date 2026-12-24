import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_icons.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_button.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/design/app_spinner.dart';
import 'package:swi_core/src/design/app_tone.dart';

/// [child] in a sheet from the bottom of a phone, or a dialog in the middle of
/// anything larger, under the same [title] and close button. All words are
/// already translated.
///
/// [expand] is for a child that scrolls itself, such as a list to pick from:
/// it is given the height there is, less the keyboard's. Any other child gets
/// a scroll view of its own if it is too tall.
Future<T?> showAppPanel<T>(
  BuildContext context, {
  required Widget child,
  String? title,
  String? subtitle,
  bool expand = false,
  double maxWidth = AppPanelFrame.dialogWidth,
  EdgeInsetsGeometry padding = AppPanelFrame.defaultPadding,
}) {
  if (AppScreen.of(context) == AppScreen.phone) {
    return showAppSheet<T>(context, title: title, subtitle: subtitle, expand: expand, padding: padding, child: child);
  }
  return showAppDialog<T>(
    context,
    title: title,
    subtitle: subtitle,
    expand: expand,
    maxWidth: maxWidth,
    padding: padding,
    child: child,
  );
}

/// The sheet of [showAppPanel], whatever the screen.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget child,
  String? title,
  String? subtitle,
  bool expand = false,
  EdgeInsetsGeometry padding = AppPanelFrame.defaultPadding,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppPanelFrame.sheetWidth),
    sheetAnimationStyle: AppMotion.reduced(context) ? AnimationStyle.noAnimation : null,
    builder: (_) => AppPanelFrame(
      title: title,
      subtitle: subtitle,
      expand: expand,
      padding: padding,
      sheet: true,
      child: child,
    ),
  );
}

/// The dialog of [showAppPanel], whatever the screen.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required Widget child,
  String? title,
  String? subtitle,
  bool expand = false,
  bool dismissible = true,
  double maxWidth = AppPanelFrame.dialogWidth,
  EdgeInsetsGeometry padding = AppPanelFrame.defaultPadding,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    builder: (_) => Dialog(
      clipBehavior: Clip.antiAlias,
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: AppPanelFrame(title: title, subtitle: subtitle, expand: expand, padding: padding, child: child),
    ),
  );
}

/// The head of a sheet or a dialog, over its child.
class AppPanelFrame extends StatelessWidget {
  const AppPanelFrame({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.expand = false,
    this.sheet = false,
    this.padding = defaultPadding,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final bool expand;

  /// With a handle to pull it by.
  final bool sheet;
  final EdgeInsetsGeometry padding;

  static const double dialogWidth = 560.0;
  static const double sheetWidth = 640.0;
  static const EdgeInsets defaultPadding = EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg);

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final body = Padding(padding: padding, child: child);
    return SafeArea(
      top: false,
      // The keyboard covers the home indicator.
      bottom: sheet && keyboard == 0,
      child: Padding(
        // A dialog is already lifted by its own route.
        padding: EdgeInsets.only(bottom: sheet ? keyboard : 0),
        child: Column(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (sheet) const AppSheetHandle(),
            if (title != null) _Head(title: title!, subtitle: subtitle, sheet: sheet) else if (!sheet) const SizedBox(height: AppSpacing.lg),
            if (expand) Expanded(child: body) else Flexible(child: SingleChildScrollView(child: body)),
          ],
        ),
      ),
    );
  }
}

/// The short line a sheet is pulled by.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36.0,
        height: 4.0,
        margin: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
        decoration: BoxDecoration(color: context.appTokens.border, borderRadius: BorderRadius.circular(2.0)),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.title, required this.subtitle, required this.sheet});

  final String title;
  final String? subtitle;
  final bool sheet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, sheet ? 0 : AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleLarge.copyWith(color: tokens.text),
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!, style: AppTypography.bodySmall.copyWith(color: tokens.textMuted)),
              ],
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(AppIcons.close, size: AppIconSize.large, color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Asks before what cannot be taken back. True only when [confirmLabel] is
/// tapped: closing it any other way is a no.
///
/// [confirmLabel] says what will happen ("Delete"), not "OK": it is read on
/// its own by someone in a hurry.
Future<bool> showAppConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  AppTone tone = AppTone.error,
  IconData? icon,
  Widget? leading,
}) async {
  final phone = AppScreen.of(context) == AppScreen.phone;
  final prompt = AppPrompt(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    tone: tone,
    icon: icon,
    leading: leading,
  );
  final confirmed = phone
      ? await showAppSheet<bool>(
          context,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
          child: prompt,
        )
      : await showAppDialog<bool>(
          context,
          maxWidth: 420.0,
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
          child: prompt,
        );
  return confirmed ?? false;
}

/// The question of [showAppConfirm]: what, what follows, and the two answers
/// side by side. Pops true or false.
class AppPrompt extends StatelessWidget {
  const AppPrompt({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.tone = AppTone.error,
    this.icon,
    this.leading,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final AppTone tone;
  final IconData? icon;

  /// In place of the icon in its disc.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final color = tone.color(tokens);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading ??
            DecoratedBox(
              decoration: BoxDecoration(color: tokens.container(color), shape: BoxShape.circle),
              child: SizedBox.square(dimension: 60.0, child: Icon(icon ?? tone.icon, size: 28.0, color: color)),
            ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: AppTypography.titleLarge.copyWith(color: tokens.text)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(message, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: tokens.textMuted)),
        const SizedBox(height: AppSpacing.xl),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppButton(
                label: cancelLabel,
                kind: AppButtonKind.outline,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            Expanded(
              child: AppButton(
                label: confirmLabel,
                kind: tone == AppTone.error ? AppButtonKind.danger : AppButtonKind.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A wait with nothing else to do meanwhile: a small card over the page.
class AppLoadingDialog extends StatelessWidget {
  const AppLoadingDialog({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      constraints: const BoxConstraints(maxWidth: 280.0),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.lg,
          children: [
            const AppSpinner(size: 32.0),
            Text(label, textAlign: TextAlign.center, style: AppTypography.label.copyWith(color: context.appTokens.text)),
          ],
        ),
      ),
    );
  }
}
