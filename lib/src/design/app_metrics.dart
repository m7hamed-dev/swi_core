import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';

/// The distances between things, in steps of four.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// How round a corner is, by what it belongs to. A control sits inside a card
/// and is one step less round than it; the two apps had eleven radii between
/// them, from 5 to 24.
class AppRadii {
  const AppRadii._();

  /// A badge, a thumbnail, a tooltip.
  static const double small = 8.0;

  /// Buttons, inputs, menus.
  static const double control = 12.0;

  /// Cards, grouped lists, dialogs, messages.
  static const double card = 16.0;

  /// A bottom sheet's top.
  static const double sheet = 24.0;

  static const BorderRadius smallAll = BorderRadius.all(Radius.circular(small));
  static const BorderRadius controlAll = BorderRadius.all(Radius.circular(control));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  /// A panel that floats over a map.
  static const BorderRadius sheetAll = BorderRadius.all(Radius.circular(sheet));
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(sheet));
}

/// The sizes an icon is drawn at.
class AppIconSize {
  const AppIconSize._();

  /// Beside a caption, inside a badge.
  static const double small = 16.0;

  /// Inside a button, an input or a row.
  static const double medium = 20.0;

  /// On its own: an app bar's, a tab's.
  static const double large = 24.0;
}

/// How tall a control is. A finger needs 44 points or more; a mouse does with
/// less, and a desktop toolbar of 48 point buttons looks clumsy.
class AppControlSize {
  const AppControlSize._();

  static const double touch = 48.0;
  static const double compact = 40.0;
}

/// How long things take to move, and along what curve. Short: a change is
/// shown, not performed.
class AppMotion {
  const AppMotion._();

  /// A press, a hover.
  static const Duration fast = Duration(milliseconds: 120);

  /// A state replacing another, a card opening.
  static const Duration medium = Duration(milliseconds: 220);

  /// An illustration, a message arriving.
  static const Duration slow = Duration(milliseconds: 360);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Whether the person asked their system for less motion.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or none for someone who asked for less motion.
  static Duration of(BuildContext context, Duration duration) => reduced(context) ? Duration.zero : duration;
}

/// The two shadows there are. A dark surface is set apart by its tone, where a
/// shadow only muddies the edge.
class AppShadows {
  const AppShadows._();

  /// Under a card on a white page.
  static List<BoxShadow> card(AppTokens tokens) => identical(tokens, AppTokens.dark)
      ? const []
      : const [BoxShadow(color: Color(0x0A101828), blurRadius: 12.0, offset: Offset(0, 2))];

  /// Under what floats over the page: a message, a menu.
  static List<BoxShadow> floating(AppTokens tokens) => [
    BoxShadow(
      color: identical(tokens, AppTokens.dark) ? const Color(0x66020617) : const Color(0x1F101828),
      blurRadius: 28.0,
      offset: const Offset(0, 8),
    ),
  ];
}

/// The sizes of screen there is a layout for.
enum AppScreen {
  /// A phone: one column, a bar at the bottom, actions in sheets.
  phone,

  /// A tablet, or a small window: a folded side menu, two columns.
  tablet,

  /// A computer: the side menu beside the page, tables.
  desktop;

  static const double tabletFrom = 768.0;
  static const double desktopFrom = 1024.0;

  static AppScreen of(BuildContext context) => forWidth(MediaQuery.sizeOf(context).width);

  static AppScreen forWidth(double width) => width < tabletFrom
      ? phone
      : width < desktopFrom
      ? tablet
      : desktop;
}

/// The tokens of the theme around a widget.
extension AppTokensOf on BuildContext {
  AppTokens get appTokens => AppTokens.of(Theme.of(this).brightness);
}
