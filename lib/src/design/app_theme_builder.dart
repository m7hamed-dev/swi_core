import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/constants/colors.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// The theme both apps are drawn with.
///
/// Each had written its own, from the same colours but with its own corners
/// (8 in one, 14 in the other), its own input padding, and Material's default
/// pill for every button neither had thought of. An app now says only what is
/// its own: its [page] colour and its extensions.
ThemeData buildAppTheme(
  Brightness brightness, {
  Color primary = AppColors.primary,
  Color secondary = AppColors.secondary,
  Color? page,
  Iterable<ThemeExtension<dynamic>> extensions = const [],
}) {
  final isDark = brightness == Brightness.dark;
  final t = AppTokens.of(brightness);
  final background = page ?? t.background;
  final accent = isDark ? t.primaryText : primary;

  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
    primary: primary,
    onPrimary: Colors.white,
    secondary: secondary,
    surface: t.surface,
    onSurface: t.text,
    onSurfaceVariant: t.textMuted,
    surfaceContainerLowest: background,
    surfaceContainerLow: t.surfaceAlt,
    surfaceContainer: t.surface,
    surfaceContainerHigh: t.surfaceRaised,
    surfaceContainerHighest: t.surfaceAlt,
    outline: t.border,
    outlineVariant: t.divider,
    error: t.error,
    shadow: t.shadow,
    scrim: t.overlay,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: AppFonts.family,
    textTheme: AppTypography.textTheme(text: t.text, muted: t.textMuted),
    scaffoldBackgroundColor: background,
    canvasColor: t.surface,
    cardColor: t.surface,
    dividerColor: t.divider,
    hoverColor: t.hover,
    highlightColor: t.hover,
    focusColor: t.focus.withValues(alpha: .12),
    splashColor: primary.withValues(alpha: isDark ? .14 : .08),
    disabledColor: t.textDisabled,
    shadowColor: t.shadow,
    extensions: extensions,

    //! Chrome
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: t.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppTypography.titleLarge.copyWith(color: t.text),
      iconTheme: IconThemeData(color: t.text, size: AppIconSize.large),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: t.surface, surfaceTintColor: Colors.transparent),
    cardTheme: CardThemeData(
      color: t.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.cardAll),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? t.surfaceRaised : t.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: t.overlay,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      titleTextStyle: AppTypography.titleLarge.copyWith(color: t.text),
      contentTextStyle: AppTypography.body.copyWith(color: t.textMuted),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sheet))),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: t.overlay,
      dragHandleColor: t.border,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shadowColor: t.shadow,
      textStyle: AppTypography.body.copyWith(color: t.text),
      shape: RoundedRectangleBorder(borderRadius: AppRadii.controlAll, side: BorderSide(color: t.border)),
    ),
    menuTheme: MenuThemeData(style: _menuStyle(t)),
    dropdownMenuTheme: DropdownMenuThemeData(menuStyle: _menuStyle(t)),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: isDark ? t.surfaceRaised : t.text,
        borderRadius: AppRadii.smallAll,
        border: isDark ? Border.all(color: t.border) : null,
      ),
      textStyle: AppTypography.caption.copyWith(color: isDark ? t.text : Colors.white),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? t.surfaceRaised : t.text,
      contentTextStyle: AppTypography.body.copyWith(color: isDark ? t.text : Colors.white),
      actionTextColor: AppTokens.dark.primaryText,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.cardAll),
    ),

    //! Buttons, for the places Material draws its own
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: t.surfaceAlt,
        disabledForegroundColor: t.textDisabled,
        textStyle: AppTypography.button,
        shape: _buttonShape,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(elevation: 0, textStyle: AppTypography.button, shape: _buttonShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.text,
        side: BorderSide(color: t.border),
        textStyle: AppTypography.button,
        shape: _buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: accent, textStyle: AppTypography.button, shape: _buttonShape),
    ),

    //! Content
    iconTheme: IconThemeData(color: t.text),
    dividerTheme: DividerThemeData(color: t.divider, thickness: 1.0, space: 1.0),
    listTileTheme: ListTileThemeData(
      iconColor: t.textMuted,
      textColor: t.text,
      selectedColor: accent,
      selectedTileColor: t.selected,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: t.surfaceAlt,
      selectedColor: t.selected,
      side: BorderSide(color: t.border),
      labelStyle: AppTypography.labelSmall.copyWith(color: t.text),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.smallAll),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5.0))),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? t.textDisabled.withValues(alpha: .3)
            : _selected(s, primary, Colors.transparent),
      ),
      side: BorderSide(color: t.textMuted, width: 1.5),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => _selected(s, Colors.white, t.textMuted)),
      trackColor: WidgetStateProperty.resolveWith((s) => _selected(s, primary, t.surfaceAlt)),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => _selected(s, primary, t.border)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: t.surfaceAlt,
      circularTrackColor: Colors.transparent,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: primary.withValues(alpha: .3),
      selectionHandleColor: primary,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(t.textMuted.withValues(alpha: .45)),
      radius: const Radius.circular(AppRadii.small),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? t.surfaceAlt : t.surface,
      hintStyle: AppTypography.fieldText.copyWith(color: t.textMuted),
      labelStyle: AppTypography.fieldText.copyWith(color: t.textMuted),
      errorStyle: AppTypography.caption.copyWith(color: t.error),
      // Told in full: one line cut off what was wrong on a narrow phone.
      errorMaxLines: 3,
      prefixIconColor: t.textMuted,
      suffixIconColor: t.textMuted,
      contentPadding: const EdgeInsets.all(14.0),
      border: _inputBorder(t.border),
      enabledBorder: _inputBorder(t.border),
      focusedBorder: _inputBorder(isDark ? t.focus : primary, 1.5),
      errorBorder: _inputBorder(t.error),
      focusedErrorBorder: _inputBorder(t.error, 1.5),
      disabledBorder: _inputBorder(t.border.withValues(alpha: .6)),
    ),
  );
}

const _buttonShape = RoundedRectangleBorder(borderRadius: AppRadii.controlAll);

Color _selected(Set<WidgetState> states, Color on, Color off) => states.contains(WidgetState.selected) ? on : off;

OutlineInputBorder _inputBorder(Color color, [double width = 1.0]) => OutlineInputBorder(
  borderRadius: AppRadii.controlAll,
  borderSide: BorderSide(color: color, width: width),
);

MenuStyle _menuStyle(AppTokens t) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(t.surfaceRaised),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  side: WidgetStatePropertyAll(BorderSide(color: t.border)),
  shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: AppRadii.controlAll)),
);
