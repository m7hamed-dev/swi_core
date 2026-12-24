import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';

/// One tab of a [FloatingNavBar].
@immutable
class NavBarItem {
  const NavBarItem({required this.icon, required this.label, this.badge});

  final IconData icon;
  final String label;

  /// What a dot on the icon stands for, such as "unread ones"; null for no
  /// dot. Read out after the label.
  final String? badge;
}

/// The bottom bar of both apps on a phone: a glass capsule floating over the
/// page, which scrolls on beneath it.
///
/// For `Scaffold.bottomNavigationBar`, with `extendBody: true`. The scaffold
/// then tells the body how much of it the bar covers, as the bottom of
/// `MediaQuery.paddingOf`; a list adds that to its own padding.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<NavBarItem> items;

  /// The lit tab; null when the page on screen is none of them.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  static const double height = 64.0;

  /// The widest it gets, on a tablet.
  static const double maxWidth = 480.0;

  /// Below the capsule: close to the edge over a gesture bar, which is only a
  /// line, and clear of Android's three buttons.
  static double _gap(double inset) {
    if (inset == 0) return 12.0;
    return inset >= 40.0 ? inset + 6.0 : math.max(inset - 10.0, 12.0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tokens = isDark ? AppTokens.dark : AppTokens.light;
    const radius = BorderRadius.all(Radius.circular(height / 2));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The phone's own buttons, where it has them, sit on the page under the
      // capsule: dark on a light page. They were white on white.
      //
      // And the status bar's, for a page with no app bar to set them: left
      // out here, Android drew them white, on white.
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0, 0, 16.0, _gap(MediaQuery.viewPaddingOf(context).bottom)),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: isDark ? const Color(0x73020617) : const Color(0x26101828),
                    blurRadius: 28.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: (isDark ? tokens.surfaceRaised : tokens.surface).withValues(alpha: isDark ? .76 : .78),
                      borderRadius: radius,
                      border: Border.all(color: Colors.white.withValues(alpha: isDark ? .12 : .85)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: SizedBox(
                        height: height - 8.0,
                        child: Material(
                          type: MaterialType.transparency,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final labelSize = _Tab.fittingLabelSize(context, items, constraints.maxWidth / items.length);
                              return Row(
                                children: [
                                  for (final (index, item) in items.indexed)
                                    Expanded(
                                      child: _Tab(
                                        item: item,
                                        labelSize: labelSize,
                                        selected: index == selectedIndex,
                                        tokens: tokens,
                                        onTap: () => onSelected(index),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.labelSize,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final NavBarItem item;
  final double labelSize;
  final bool selected;
  final AppTokens tokens;
  final VoidCallback onTap;

  static const double _labelPadding = 4.0;
  static const double _labelSize = 11.5;

  static TextStyle _labelStyle(double size, {required bool selected}) => AppTypography.labelSmall.copyWith(
    fontSize: size,
    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
  );

  static TextScaler _scaler(BuildContext context) => MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);

  /// The size at which the longest name fits its tab, for all of them: each
  /// shrunk by itself, "Refrigerators" came out half the size of "More".
  static double fittingLabelSize(BuildContext context, List<NavBarItem> items, double tabWidth) {
    var widest = 0.0;
    for (final item in items) {
      final painter = TextPainter(
        text: TextSpan(text: item.label, style: _labelStyle(_labelSize, selected: true)),
        textDirection: Directionality.of(context),
        textScaler: _scaler(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final room = tabWidth - _labelPadding * 2;
    // Not under 9: past that the one long name shrinks alone.
    return widest <= room ? _labelSize : math.max(_labelSize * room / widest, 9.0);
  }

  @override
  Widget build(BuildContext context) {
    final color = selected ? tokens.primaryText : tokens.text.withValues(alpha: .78);
    return Semantics(
      button: true,
      selected: selected,
      label: [item.label, ?item.badge].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: tokens.primaryText.withValues(alpha: selected ? .12 : 0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2.0,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(item.icon, size: 22.0, color: color),
                  PositionedDirectional(
                    top: -1.0,
                    end: -2.0,
                    child: AnimatedScale(
                      scale: item.badge == null ? 0 : 1,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tokens.primaryText,
                          shape: BoxShape.circle,
                          // Cut out of the icon under it.
                          border: Border.all(color: tokens.surface, width: 1.5),
                        ),
                        child: const SizedBox.square(dimension: 10.0),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _labelPadding),
                // A long name, or large text, shrinks to its tab instead of
                // being cut.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    textScaler: _scaler(context),
                    style: _labelStyle(labelSize, selected: selected).copyWith(color: color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
