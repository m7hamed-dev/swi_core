import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The one typeface of the app and the dashboard.
///
/// IBM Plex Sans Arabic, bundled in this package in five weights (300 to
/// 700). It carries Latin and both digit sets, so English, numbers, money and
/// dates are set in it too, with no fallback to a second font.
class AppFonts {
  const AppFonts._();

  /// For `ThemeData.fontFamily` and `TextStyle.fontFamily`: a font declared
  /// by a package is registered under the package's name.
  static const String family = 'packages/swi_core/IBMPlexSansArabic';

  /// The files, for what draws text without Flutter's font registry, as the
  /// PDF exports do.
  static const String _dir = 'packages/swi_core/assets/fonts/IBMPlexSansArabic';
  static const String regularAsset = '$_dir/IBMPlexSansArabic-Regular.ttf';
  static const String mediumAsset = '$_dir/IBMPlexSansArabic-Medium.ttf';
  static const String semiBoldAsset = '$_dir/IBMPlexSansArabic-SemiBold.ttf';
  static const String boldAsset = '$_dir/IBMPlexSansArabic-Bold.ttf';

  /// Registers the five weights by hand, for widget tests: `flutter test`
  /// draws every glyph as a box until a font is loaded, so a golden would
  /// prove nothing about Arabic.
  static Future<void> loadForTests() async {
    final loader = FontLoader(family);
    for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('$_dir/IBMPlexSansArabic-$weight.ttf'));
    }
    await loader.load();
  }
}

/// The type scale both apps use, by role rather than by size.
///
/// Arabic needs more room between lines than Latin: its dots and marks reach
/// above and below the letters. Running text gets 1.6, short labels less.
/// Sizes step by a ratio of about 1.15 so that two neighbouring roles look
/// different without one shouting. Colours come from the theme.
class AppTypography {
  const AppTypography._();

  static const _f = AppFonts.family;

  //! Display: the one large number or word on a page.
  static const display = TextStyle(fontFamily: _f, fontSize: 32.0, fontWeight: FontWeight.w700, height: 1.25);

  //! Headings: a phone page's own title, a dialog's, a section's.
  static const pageTitle = TextStyle(fontFamily: _f, fontSize: 26.0, fontWeight: FontWeight.w700, height: 1.3);
  static const headingLarge = TextStyle(fontFamily: _f, fontSize: 24.0, fontWeight: FontWeight.w700, height: 1.3);
  static const heading = TextStyle(fontFamily: _f, fontSize: 20.0, fontWeight: FontWeight.w600, height: 1.35);

  //! Titles: a card's, a dialog's, a list row's.
  static const titleLarge = TextStyle(fontFamily: _f, fontSize: 18.0, fontWeight: FontWeight.w600, height: 1.4);
  static const title = TextStyle(fontFamily: _f, fontSize: 16.0, fontWeight: FontWeight.w600, height: 1.45);
  static const rowTitle = TextStyle(fontFamily: _f, fontSize: 15.0, fontWeight: FontWeight.w600, height: 1.45);
  static const titleSmall = TextStyle(fontFamily: _f, fontSize: 14.0, fontWeight: FontWeight.w600, height: 1.45);

  //! Body: running text.
  static const bodyLarge = TextStyle(fontFamily: _f, fontSize: 16.0, fontWeight: FontWeight.w400, height: 1.6);
  static const body = TextStyle(fontFamily: _f, fontSize: 14.0, fontWeight: FontWeight.w400, height: 1.6);
  static const bodySmall = TextStyle(fontFamily: _f, fontSize: 13.0, fontWeight: FontWeight.w400, height: 1.55);

  //! Labels: short text on controls, chips, tabs and badges.
  static const label = TextStyle(fontFamily: _f, fontSize: 14.0, fontWeight: FontWeight.w500, height: 1.4);
  static const labelSmall = TextStyle(fontFamily: _f, fontSize: 12.0, fontWeight: FontWeight.w500, height: 1.35);

  //! Captions: timestamps, hints, helper text.
  static const caption = TextStyle(fontFamily: _f, fontSize: 12.0, fontWeight: FontWeight.w400, height: 1.45);

  //! Buttons
  static const button = TextStyle(fontFamily: _f, fontSize: 14.0, fontWeight: FontWeight.w600, height: 1.2);

  //! Tables
  static const tableHeader = TextStyle(fontFamily: _f, fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.3);
  static const tableCell = TextStyle(fontFamily: _f, fontSize: 13.5, fontWeight: FontWeight.w400, height: 1.45);

  //! Forms
  static const fieldLabel = TextStyle(fontFamily: _f, fontSize: 13.0, fontWeight: FontWeight.w500, height: 1.4);
  static const fieldText = TextStyle(fontFamily: _f, fontSize: 14.0, fontWeight: FontWeight.w400, height: 1.5);

  /// Material's slots filled from the roles above, in [text] with secondary
  /// text in [muted].
  static TextTheme textTheme({required Color text, required Color muted}) {
    return TextTheme(
      displayLarge: display.copyWith(fontSize: 40.0, color: text),
      displayMedium: display.copyWith(fontSize: 36.0, color: text),
      displaySmall: display.copyWith(color: text),
      headlineLarge: headingLarge.copyWith(fontSize: 28.0, color: text),
      headlineMedium: headingLarge.copyWith(color: text),
      headlineSmall: heading.copyWith(color: text),
      titleLarge: titleLarge.copyWith(color: text),
      titleMedium: title.copyWith(color: text),
      titleSmall: titleSmall.copyWith(color: text),
      bodyLarge: bodyLarge.copyWith(color: text),
      bodyMedium: body.copyWith(color: text),
      bodySmall: bodySmall.copyWith(color: muted),
      labelLarge: label.copyWith(color: text),
      labelMedium: labelSmall.copyWith(color: text),
      labelSmall: caption.copyWith(color: muted),
    );
  }
}
