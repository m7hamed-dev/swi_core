import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/design/app_tone.dart';

/// What a screen shows when it has no content of its own to show.
enum AppStateKind {
  /// Nothing here yet. A normal state: drawn in the brand's colour, not red.
  empty(AppTone.info),

  /// Nothing matches the search or the filter.
  noResults(AppTone.info),

  /// The phone has no internet.
  offline(AppTone.warning),

  /// The server took too long, or could not be reached.
  timeout(AppTone.warning),

  /// The server failed.
  serverError(AppTone.error),

  /// The session is over: sign in again.
  sessionExpired(AppTone.warning),

  /// The person may not see this.
  forbidden(AppTone.warning),

  /// It was here, and is not any more.
  notFound(AppTone.info),

  /// Something went wrong, and nothing more is known about it.
  error(AppTone.error),
  success(AppTone.success),
  warning(AppTone.warning);

  const AppStateKind(this.tone);

  final AppTone tone;
}

/// The drawing over a state's words. One hand for all of them: an object in
/// thin lines on a soft disc, a badge in the state's colour on its corner,
/// and a few sparks. Drawn in code from the theme's colours, so it is sharp
/// at any size and right in the dark, with no file to load.
///
/// It arrives once, in under half a second, and then stays still.
class AppIllustration extends StatelessWidget {
  const AppIllustration(this.kind, {super.key, this.height = 132.0, this.glyph});

  final AppStateKind kind;
  final double height;

  /// What would have been here, such as a bell or a refrigerator: shown on
  /// the card of an [AppStateKind.empty] in place of the open box.
  final IconData? glyph;

  static const _aspect = 200.0 / 160.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final glyph = kind == AppStateKind.empty ? this.glyph : null;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: height,
          width: height * _aspect,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: AppMotion.reduced(context) ? 1.0 : 0.0, end: 1.0),
            duration: AppMotion.of(context, const Duration(milliseconds: 480)),
            builder: (context, t, _) => CustomPaint(
              painter: _ScenePainter(kind: kind, tokens: tokens, t: t, withGlyph: glyph != null),
              child: glyph == null
                  ? null
                  : Align(
                      alignment: const Alignment(0, -.14),
                      child: Opacity(
                        opacity: _arrive(t),
                        child: Icon(glyph, size: height * .27, color: tokens.primaryText),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The object's own part of the animation: the first two thirds.
double _arrive(double t) => Curves.easeOutCubic.transform((t / .66).clamp(0.0, 1.0));

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.kind, required this.tokens, required this.t, required this.withGlyph});

  final AppStateKind kind;
  final AppTokens tokens;
  final double t;
  final bool withGlyph;

  static const _width = 200.0;
  static const _height = 160.0;

  bool get _dark => identical(tokens, AppTokens.dark);
  Color get _tone => kind.tone.color(tokens);

  /// The outline: quieter than text, clear of the disc.
  Color get _ink => _dark ? const Color(0xFFB6C2D4) : const Color(0xFF475467);
  Color get _paper => _dark ? tokens.surfaceRaised : tokens.surface;
  Color get _wash => tokens.primaryText.withValues(alpha: _dark ? .22 : .12);

  Paint _stroke([Color? color, double width = 2.6]) => Paint()
    ..color = color ?? _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill(Color color) => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _width, size.height / _height);

    _stage(canvas);

    final arrive = _arrive(t);
    canvas.saveLayer(
      const Rect.fromLTWH(0, 0, _width, _height),
      Paint()..color = Colors.white.withValues(alpha: arrive),
    );
    canvas.translate(0, 10.0 * (1 - arrive));
    switch (kind) {
      case AppStateKind.empty:
        withGlyph ? _cards(canvas) : _box(canvas);
      case AppStateKind.noResults:
        _list(canvas);
      case AppStateKind.offline:
        _cloud(canvas);
      case AppStateKind.timeout:
        _clock(canvas);
      case AppStateKind.serverError:
        _server(canvas);
      case AppStateKind.sessionExpired:
        _idCard(canvas);
      case AppStateKind.forbidden:
        _shield(canvas);
      case AppStateKind.notFound:
      case AppStateKind.error:
        _page(canvas);
      case AppStateKind.success:
        _seal(canvas);
      case AppStateKind.warning:
        _triangle(canvas);
    }
    canvas.restore();

    _badge(canvas);
  }

  //! The stage

  void _stage(Canvas canvas) {
    final disc = _tone.withValues(alpha: _dark ? .13 : .08);
    canvas
      ..drawCircle(const Offset(100, 78), 64, _fill(disc))
      ..drawLine(const Offset(46, 141), const Offset(154, 141), _stroke(tokens.border))
      ..drawLine(const Offset(33, 141), const Offset(37, 141), _stroke(tokens.border))
      ..drawLine(const Offset(163, 141), const Offset(169, 141), _stroke(tokens.border));

    // Three sparks, the same three in every scene.
    final spark = _tone.withValues(alpha: (_dark ? .75 : .55) * Curves.easeOut.transform(t));
    canvas
      ..drawCircle(const Offset(30, 58), 3.2, _stroke(spark, 2.0))
      ..drawCircle(const Offset(170, 84), 2.4, _fill(spark))
      ..drawLine(const Offset(162, 30), const Offset(162, 40), _stroke(spark, 2.2))
      ..drawLine(const Offset(157, 35), const Offset(167, 35), _stroke(spark, 2.2));
  }

  void _solid(Canvas canvas, Path path, [Color? color]) => canvas
    ..drawPath(path, _fill(color ?? _paper))
    ..drawPath(path, _stroke());

  void _lines(Canvas canvas, List<(double, double, double)> lines) {
    for (final (x, y, width) in lines) {
      canvas.drawLine(Offset(x, y), Offset(x + width, y), _stroke(tokens.border, 4.0));
    }
  }

  static Path _rounded(double left, double top, double width, double height, double radius) =>
      Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, width, height), Radius.circular(radius)));

  //! The objects

  /// An open carton, its flaps out.
  void _box(Canvas canvas) {
    _solid(
      canvas,
      Path()
        ..moveTo(62, 80)
        ..lineTo(100, 66)
        ..lineTo(138, 80)
        ..lineTo(100, 94)
        ..close(),
      Color.alphaBlend(_wash, _paper),
    );
    _solid(
      canvas,
      Path()
        ..moveTo(62, 80)
        ..lineTo(100, 94)
        ..lineTo(100, 140)
        ..lineTo(62, 125)
        ..close(),
    );
    _solid(
      canvas,
      Path()
        ..moveTo(138, 80)
        ..lineTo(100, 94)
        ..lineTo(100, 140)
        ..lineTo(138, 125)
        ..close(),
    );
    // The flaps, over the front.
    _solid(
      canvas,
      Path()
        ..moveTo(62, 80)
        ..lineTo(48, 94)
        ..lineTo(86, 108)
        ..lineTo(100, 94)
        ..close(),
    );
    _solid(
      canvas,
      Path()
        ..moveTo(138, 80)
        ..lineTo(152, 94)
        ..lineTo(114, 108)
        ..lineTo(100, 94)
        ..close(),
    );
    // What is not in it: a dotted way in.
    for (final (index, y) in const [28.0, 38.0, 48.0].indexed) {
      canvas.drawCircle(Offset(100, y), 1.8 + index * .5, _fill(tokens.primaryText.withValues(alpha: .35 + index * .2)));
    }
  }

  /// Two cards, the front one for the glyph.
  void _cards(Canvas canvas) {
    canvas
      ..save()
      ..translate(100, 86)
      ..rotate(-9 * math.pi / 180)
      ..translate(-100, -86);
    _solid(canvas, _rounded(62, 34, 76, 98, 14), Color.alphaBlend(_wash, _paper));
    canvas.restore();
    _solid(canvas, _rounded(62, 36, 76, 100, 14));
    _lines(canvas, const [(82, 108, 36), (89, 120, 22)]);
  }

  /// A list, with a magnifier passing over it.
  void _list(Canvas canvas) {
    _solid(canvas, _rounded(54, 30, 78, 106, 14));
    for (final y in const [50.0, 74.0, 98.0]) {
      canvas.drawCircle(Offset(71, y), 6, _fill(_wash));
      _lines(canvas, [(85, y, 30)]);
    }
    canvas
      ..drawLine(const Offset(140, 118), const Offset(154, 132), _stroke(_ink, 8.0))
      ..drawLine(const Offset(140, 118), const Offset(154, 132), _stroke(_paper, 3.0))
      ..drawCircle(const Offset(124, 102), 23, _fill(_paper))
      ..drawCircle(const Offset(124, 102), 23, _fill(_wash))
      ..drawCircle(const Offset(124, 102), 23, _stroke())
      ..drawArc(
        Rect.fromCircle(center: const Offset(124, 102), radius: 15),
        math.pi * 1.05,
        math.pi * .4,
        false,
        _stroke(tokens.primaryText),
      );
  }

  void _cloud(Canvas canvas) {
    _solid(
      canvas,
      Path()
        ..moveTo(66, 112)
        ..cubicTo(46, 112, 40, 84, 62, 78)
        ..cubicTo(62, 48, 104, 38, 114, 66)
        ..cubicTo(136, 58, 154, 78, 146, 96)
        ..cubicTo(143, 106, 136, 112, 126, 112)
        ..close(),
    );
    // The signal that does not get through.
    canvas
      ..drawCircle(const Offset(100, 100), 3, _fill(tokens.primaryText))
      ..drawArc(
        Rect.fromCircle(center: const Offset(100, 102), radius: 13),
        -math.pi * .78,
        math.pi * .56,
        false,
        _stroke(tokens.primaryText, 3.0),
      )
      ..drawArc(
        Rect.fromCircle(center: const Offset(100, 104), radius: 25),
        -math.pi * .76,
        math.pi * .52,
        false,
        _stroke(tokens.border, 3.0),
      );
  }

  void _clock(Canvas canvas) {
    const center = Offset(100, 84);
    canvas
      ..drawLine(const Offset(72, 128), const Offset(64, 140), _stroke())
      ..drawLine(const Offset(128, 128), const Offset(136, 140), _stroke())
      ..drawCircle(center, 50, _fill(_paper))
      ..drawCircle(center, 50, _stroke())
      ..drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(Rect.fromCircle(center: center, radius: 38), -math.pi / 2, math.pi * .62, false)
          ..close(),
        _fill(_wash),
      );
    for (var hour = 0; hour < 12; hour += 3) {
      final angle = hour * math.pi / 6;
      final out = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawLine(center + out * 40, center + out * 43, _stroke(tokens.border, 3.0));
    }
    canvas
      ..drawLine(center, const Offset(100, 54), _stroke(null, 3.2))
      ..drawLine(center, const Offset(120, 96), _stroke(tokens.primaryText, 3.2))
      ..drawCircle(center, 3.6, _fill(_ink));
  }

  void _server(Canvas canvas) {
    for (final (index, top) in const [34.0, 70.0, 106.0].indexed) {
      _solid(canvas, _rounded(54, top, 92, 30, 9), index == 1 ? Color.alphaBlend(_wash, _paper) : null);
      canvas
        ..drawCircle(Offset(70, top + 15), 3.4, _fill(index == 2 ? _tone : tokens.primaryText))
        ..drawCircle(Offset(81, top + 15), 3.4, _fill(tokens.border));
      _lines(canvas, [(104, top + 15, 26)]);
    }
  }

  void _idCard(Canvas canvas) {
    // The strap and its clip.
    canvas
      ..drawLine(const Offset(84, 18), const Offset(97, 38), _stroke(tokens.primaryText, 4.0))
      ..drawLine(const Offset(116, 18), const Offset(103, 38), _stroke(tokens.primaryText, 4.0));
    _solid(canvas, _rounded(62, 42, 76, 94, 14));
    _solid(canvas, _rounded(90, 36, 20, 12, 5));
    canvas
      ..drawCircle(const Offset(100, 76), 11, _fill(_wash))
      ..drawCircle(const Offset(100, 76), 11, _stroke())
      ..drawPath(
        Path()
          ..moveTo(80, 108)
          ..cubicTo(82, 90, 118, 90, 120, 108),
        _stroke(),
      );
    _lines(canvas, const [(86, 122, 28)]);
  }

  void _shield(Canvas canvas) {
    _solid(
      canvas,
      Path()
        ..moveTo(100, 26)
        ..cubicTo(112, 36, 128, 40, 144, 40)
        ..cubicTo(146, 88, 134, 118, 100, 137)
        ..cubicTo(66, 118, 54, 88, 56, 40)
        ..cubicTo(72, 40, 88, 36, 100, 26)
        ..close(),
    );
    canvas
      ..drawPath(_rounded(82, 76, 36, 30, 8), _fill(_wash))
      ..drawPath(_rounded(82, 76, 36, 30, 8), _stroke())
      ..drawPath(
        Path()
          ..moveTo(89, 76)
          ..lineTo(89, 68)
          ..cubicTo(89, 53, 111, 53, 111, 68)
          ..lineTo(111, 76),
        _stroke(),
      )
      ..drawCircle(const Offset(100, 88), 3, _fill(_ink))
      ..drawLine(const Offset(100, 88), const Offset(100, 96), _stroke());
  }

  /// A page with its corner turned: what was not found, or did not open.
  void _page(Canvas canvas) {
    _solid(
      canvas,
      Path()
        ..moveTo(74, 28)
        ..lineTo(116, 28)
        ..lineTo(140, 52)
        ..lineTo(140, 124)
        ..quadraticBezierTo(140, 136, 128, 136)
        ..lineTo(74, 136)
        ..quadraticBezierTo(62, 136, 62, 124)
        ..lineTo(62, 40)
        ..quadraticBezierTo(62, 28, 74, 28)
        ..close(),
    );
    _solid(
      canvas,
      Path()
        ..moveTo(116, 28)
        ..lineTo(116, 44)
        ..quadraticBezierTo(116, 52, 124, 52)
        ..lineTo(140, 52)
        ..close(),
      Color.alphaBlend(_wash, _paper),
    );
    if (kind == AppStateKind.notFound) {
      // A question where the text would be.
      canvas
        ..drawPath(
          Path()
            ..moveTo(88, 78)
            ..cubicTo(88, 58, 114, 60, 113, 77)
            ..cubicTo(112, 88, 101, 87, 101, 98),
          _stroke(tokens.primaryText, 4.4),
        )
        ..drawCircle(const Offset(101, 110), 3, _fill(tokens.primaryText));
      return;
    }
    // A face that is sorry, not alarmed.
    canvas
      ..drawCircle(const Offset(88, 80), 3.4, _fill(_ink))
      ..drawCircle(const Offset(114, 80), 3.4, _fill(_ink))
      ..drawPath(
        Path()
          ..moveTo(89, 102)
          ..quadraticBezierTo(101, 92, 113, 102),
        _stroke(null, 3.0),
      );
    _lines(canvas, const [(78, 120, 34)]);
  }

  /// A rosette with a tick, which the badge would only repeat.
  void _seal(Canvas canvas) {
    const center = Offset(100, 80);
    const waves = 10;
    const steps = 180;
    final seal = Path();
    for (var i = 0; i < steps; i++) {
      final angle = i * 2 * math.pi / steps;
      final point = center + Offset(math.sin(angle), -math.cos(angle)) * (47.0 + 3.0 * math.cos(angle * waves));
      i == 0 ? seal.moveTo(point.dx, point.dy) : seal.lineTo(point.dx, point.dy);
    }
    seal.close();
    canvas
      ..drawPath(seal, _fill(_paper))
      ..drawPath(seal, _stroke())
      ..drawCircle(center, 33, _fill(_tone));
    // Drawn on, as a hand would.
    final tick = Path()
      ..moveTo(85, 81)
      ..lineTo(96, 92)
      ..lineTo(116, 70);
    final drawn = Curves.easeOut.transform(((t - .35) / .65).clamp(0.0, 1.0));
    for (final metric in tick.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * drawn), _stroke(_onTone, 6.0));
    }
  }

  void _triangle(Canvas canvas) {
    _solid(
      canvas,
      Path()
        ..moveTo(91, 35)
        ..quadraticBezierTo(100, 22, 109, 35)
        ..lineTo(152, 118)
        ..quadraticBezierTo(158, 136, 142, 136)
        ..lineTo(58, 136)
        ..quadraticBezierTo(42, 136, 48, 118)
        ..close(),
    );
    canvas
      ..drawLine(const Offset(100, 66), const Offset(100, 98), _stroke(_tone, 7.0))
      ..drawCircle(const Offset(100, 115), 4.4, _fill(_tone));
  }

  //! The badge

  /// What reads on the badge: the dark theme's tones are pale.
  Color get _onTone => _dark ? const Color(0xFF0F172A) : Colors.white;

  void _badge(Canvas canvas) {
    final mark = switch (kind) {
      AppStateKind.offline => _cross,
      AppStateKind.timeout => _retry,
      AppStateKind.serverError || AppStateKind.error => _bang,
      AppStateKind.sessionExpired => _lock,
      AppStateKind.forbidden => _bar,
      _ => null,
    };
    if (mark == null) return;
    // Pops in once the object is there.
    final pop = Curves.easeOutBack.transform(((t - .45) / .55).clamp(0.0, 1.0));
    canvas
      ..save()
      ..translate(140, 116)
      ..scale(pop)
      ..drawCircle(Offset.zero, 22, _fill(_paper))
      ..drawCircle(Offset.zero, 18, _fill(_tone));
    mark(canvas, _stroke(_onTone, 3.4));
    canvas.restore();
  }

  void _cross(Canvas canvas, Paint paint) => canvas
    ..drawLine(const Offset(-5.5, -5.5), const Offset(5.5, 5.5), paint)
    ..drawLine(const Offset(5.5, -5.5), const Offset(-5.5, 5.5), paint);

  void _bar(Canvas canvas, Paint paint) => canvas.drawLine(const Offset(-7, 0), const Offset(7, 0), paint);

  void _bang(Canvas canvas, Paint paint) => canvas
    ..drawLine(const Offset(0, -8), const Offset(0, 1.5), paint)
    ..drawCircle(const Offset(0, 8), 2.2, _fill(paint.color));

  void _retry(Canvas canvas, Paint paint) => canvas
    ..drawArc(Rect.fromCircle(center: Offset.zero, radius: 7.5), -math.pi * .15, math.pi * 1.55, false, paint)
    ..drawPath(
      Path()
        ..moveTo(1.5, -11.5)
        ..lineTo(6.8, -4.6)
        ..lineTo(-1.6, -3.6)
        ..close(),
      _fill(paint.color),
    );

  void _lock(Canvas canvas, Paint paint) => canvas
    ..drawPath(_rounded(-7, -1.5, 14, 10.5, 3), _fill(paint.color))
    ..drawArc(Rect.fromCircle(center: const Offset(0, -2), radius: 4.6), math.pi, math.pi, false, paint..strokeWidth = 2.8);

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.t != t || old.kind != kind || !identical(old.tokens, tokens) || old.withGlyph != withGlyph;
}
