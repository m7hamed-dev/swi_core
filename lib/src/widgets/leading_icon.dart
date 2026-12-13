import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';

/// The icon at the start of a row, on a neutral square. Colour is left to the
/// status; a pastel behind every icon left nothing to stand out.
class LeadingIcon extends StatelessWidget {
  const LeadingIcon(this.icon, {super.key, this.size = 46.0, this.showDot = false});

  final IconData icon;
  final double size;

  /// A blue dot on the corner, for something new.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(Theme.of(context).brightness);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius: BorderRadius.circular(size * .28),
              ),
              child: Icon(icon, size: size * .46, color: tokens.textMuted),
            ),
          ),
          if (showDot)
            PositionedDirectional(
              top: -2.0,
              start: -2.0,
              child: Container(
                width: 12.0,
                height: 12.0,
                decoration: BoxDecoration(
                  color: tokens.primaryText,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.surface, width: 2.0),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
