import 'package:material_ui/material_ui.dart';

/// A bare tick, drawn in the weight of the app's linear icons.
///
/// Iconsax has no tick of its own outside a circle or a square, and a
/// circled tick inside a ticked box or a coloured swatch read as a second
/// shape. Ticked boxes, chosen menu options and picked colours use this.
class AppCheckMark extends StatelessWidget {
  const AppCheckMark({super.key, this.size = 16.0, this.color, this.strokeWidth});

  final double size;

  /// Defaults to the surrounding icon colour.
  final Color? color;

  /// Defaults to the size's share of the icons' 1.5 on 24 stroke, never
  /// thinner than 1.5.
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color!;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _TickPainter(color: color, strokeWidth: strokeWidth ?? (size * 1.5 / 24 * 1.4).clamp(1.5, 4.0)),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.2, h * 0.52)
      ..lineTo(w * 0.41, h * 0.72)
      ..lineTo(w * 0.8, h * 0.3);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) => oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
