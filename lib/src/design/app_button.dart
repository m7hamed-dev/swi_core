import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/constants/colors.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/design/app_pressable.dart';
import 'package:swi_core/src/design/app_spinner.dart';

/// How much a button asks to be pressed.
enum AppButtonKind {
  /// The one thing to do here. One to a screen.
  primary,

  /// Another good thing to do: the brand colour as a wash.
  tonal,

  /// The way out: cancel, go back.
  outline,

  /// Cannot be taken back: delete, sign out.
  danger,

  /// Refusing or removing, where a solid red would shout: reject.
  dangerTonal,
}

/// The button of both apps: one height, one corner, one label style. While
/// [loading] it keeps its size and colour and takes no second tap.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.icon,
    this.leading,
    this.loading = false,
    this.enabled = true,
    this.compact = false,
    this.width,
    this.height,
    this.padding,
    this.background,
    this.foreground,
    this.border,
    this.child,
  });

  /// Already translated.
  final String label;

  /// Null draws the button as disabled.
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;

  /// In place of [icon], when it is not an icon.
  final Widget? leading;
  final bool loading;
  final bool enabled;

  /// 40 points instead of 48: a toolbar's, a card's.
  final bool compact;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;

  /// For a colour that carries a meaning of its own, such as a status's. Else
  /// [kind] decides.
  final Color? background;
  final Color? foreground;
  final BoxBorder? border;

  /// In place of the label.
  final Widget? child;

  (Color, Color, BoxBorder?) _colors(AppTokens tokens) => switch (kind) {
    AppButtonKind.primary => (AppColors.primary, Colors.white, null),
    AppButtonKind.tonal => (tokens.container(tokens.primaryText), tokens.primaryText, null),
    AppButtonKind.outline => (tokens.surface, tokens.text, Border.all(color: tokens.border)),
    AppButtonKind.danger => (AppTokens.light.error, Colors.white, null),
    AppButtonKind.dangerTonal => (tokens.container(tokens.error), tokens.error, null),
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final active = enabled && onPressed != null;
    final (kindFill, kindInk, kindBorder) = _colors(tokens);
    // Disabled is always grey, so that no caller can make it look alive.
    final fill = active || loading ? background ?? kindFill : tokens.surfaceAlt;
    final ink = active || loading ? foreground ?? kindInk : tokens.textDisabled;
    final interactive = active && !loading;

    return Semantics(
      button: true,
      enabled: interactive,
      label: child == null ? label : null,
      excludeSemantics: child == null,
      onTap: interactive ? onPressed : null,
      child: AppPressable(
        enabled: interactive,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.medium),
          width: width,
          height: height ?? (compact ? AppControlSize.compact : AppControlSize.touch),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: AppRadii.controlAll,
            border: active || loading ? border ?? (background == null ? kindBorder : null) : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: AppRadii.controlAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: interactive ? onPressed : null,
              splashColor: ink.withValues(alpha: .10),
              highlightColor: ink.withValues(alpha: .06),
              hoverColor: ink.withValues(alpha: .06),
              child: Padding(
                padding: padding ?? EdgeInsets.symmetric(horizontal: compact ? AppSpacing.md : AppSpacing.lg),
                child: Center(
                  widthFactor: 1.0,
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.medium),
                    child: loading ? AppSpinner(key: const ValueKey('loading'), color: ink) : _label(ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(Color ink) {
    if (child != null) return child!;
    final leading = this.leading ?? (icon == null ? null : Icon(icon, size: compact ? 18.0 : AppIconSize.medium, color: ink));
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        ?leading,
        // A long name, or large text, shrinks to the button rather than
        // losing its last word.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.button.copyWith(fontSize: compact ? 13.5 : 15.0, color: ink),
            ),
          ),
        ),
      ],
    );
  }
}
