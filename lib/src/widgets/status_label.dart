import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_typography.dart';

/// A status as a dot and its name. Where every row of a list has one, a
/// filled badge on each shouted over the names.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.label, required this.color, this.fontSize = 13.0});

  final String label;
  final Color color;
  final double fontSize;

  /// [color] as text: the same hue, darker on light and lighter on dark until
  /// it reads. The server sends any colour, a pale yellow among them. On a wash
  /// of the colour itself, ask for more [contrast] than on the bare page.
  static Color readable(Color color, Brightness brightness, {double contrast = 4.6}) {
    final dark = brightness == Brightness.dark;
    final ground = dark ? 0.018 : 1.0;
    var hsl = HSLColor.fromColor(color.withValues(alpha: 1));
    for (var i = 0; i < 20; i++) {
      final lum = hsl.toColor().computeLuminance();
      final reached = dark ? (lum + .05) / (ground + .05) : (ground + .05) / (lum + .05);
      if (reached >= contrast) break;
      final next = (hsl.lightness + (dark ? .04 : -.04)).clamp(0.0, 1.0);
      hsl = hsl.withLightness(next);
    }
    return hsl.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final text = readable(color, brightness);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6.0,
      children: [
        Container(
          width: 7.0,
          height: 7.0,
          decoration: BoxDecoration(color: brightness == Brightness.dark ? text : color, shape: BoxShape.circle),
        ),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(fontSize: fontSize, color: text),
          ),
        ),
      ],
    );
  }
}
