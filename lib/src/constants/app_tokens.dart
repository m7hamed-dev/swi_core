import 'package:material_ui/material_ui.dart';

/// The colours a theme is built from, in light and in dark, shared by the app
/// and the dashboard.
///
/// The dark set is a blue-tinted slate rather than black: the brand blue sits
/// on it without glare, and the steps between page, card and raised surface
/// stay visible without hard edges. A theme picks one set,
/// `isDark ? AppTokens.dark : AppTokens.light`, and widgets read the theme.
@immutable
class AppTokens {
  const AppTokens._({
    required this.background,
    required this.surfaceAlt,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.divider,
    required this.hover,
    required this.selected,
    required this.focus,
    required this.text,
    required this.textMuted,
    required this.textDisabled,
    required this.primaryText,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.containerAlpha,
    required this.shadow,
    required this.overlay,
    required this.skeleton,
    required this.skeletonHighlight,
  });

  //! Surfaces, from back to front
  /// The page behind everything.
  final Color background;

  /// Inset areas: input fills, table headers, chips.
  final Color surfaceAlt;

  /// Cards, tables, sheets: the main content surface.
  final Color surface;

  /// Dialogs, menus and popovers, above a card.
  final Color surfaceRaised;

  //! Lines
  final Color border;

  /// Between rows and list items: quieter than [border].
  final Color divider;

  //! Interaction
  final Color hover;

  /// A selected row or item: the brand blue, washed into the surface.
  final Color selected;
  final Color focus;

  //! Text
  final Color text;
  final Color textMuted;
  final Color textDisabled;

  /// The brand blue as text, an icon or a link. On the dark surfaces
  /// `#014ED7` itself is too dark to read; buttons keep it.
  final Color primaryText;

  //! States, as text and icons. The dark ones are lighter: the light
  //! theme's vibrate against a dark surface.
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final double containerAlpha;

  /// The fill under a state's text or icon, as a badge or a banner.
  Color container(Color state) => state.withValues(alpha: containerAlpha);

  final Color shadow;

  /// Behind a dialog or a sheet.
  final Color overlay;
  final Color skeleton;
  final Color skeletonHighlight;

  static const light = AppTokens._(
    background: Color(0xFFF5F7FA),
    surfaceAlt: Color(0xFFF2F4F7),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    border: Color(0xFFE4E7EC),
    divider: Color(0xFFF0F1F4),
    hover: Color(0xFFF7F9FC),
    selected: Color(0x14014ED7),
    focus: Color(0xFF014ED7),
    text: Color(0xFF101828),
    textMuted: Color(0xFF667085),
    textDisabled: Color(0xFF98A2B3),
    primaryText: Color(0xFF014ED7),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    error: Color(0xFFDC2626),
    info: Color(0xFF2563EB),
    containerAlpha: 0.10,
    shadow: Color(0x14101828),
    overlay: Color(0x80101828),
    skeleton: Color(0xFFEAECF0),
    skeletonHighlight: Color(0xFFF5F6F8),
  );

  static const dark = AppTokens._(
    background: Color(0xFF0F172A),
    surfaceAlt: Color(0xFF162033),
    surface: Color(0xFF1E293B),
    surfaceRaised: Color(0xFF253349),
    border: Color(0xFF334155),
    divider: Color(0xFF283548),
    hover: Color(0xFF243044),
    selected: Color(0x33014ED7),
    focus: Color(0xFF5B8DEF),
    text: Color(0xFFE2E8F0),
    textMuted: Color(0xFF94A3B8),
    textDisabled: Color(0xFF64748B),
    primaryText: Color(0xFF7BA4F5),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    info: Color(0xFF60A5FA),
    containerAlpha: 0.16,
    shadow: Color(0x40020617),
    overlay: Color(0xB3020617),
    skeleton: Color(0xFF273449),
    skeletonHighlight: Color(0xFF334155),
  );

  static AppTokens of(Brightness brightness) => brightness == Brightness.dark ? dark : light;
}
