import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/widgets/grouped_tile.dart';

/// A light passing over the [AppBone]s under it, while the real thing loads.
/// One for a whole screen, so they all shine together; it passes the way the
/// language reads. Still for someone who asked for less motion.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, required this.child, this.semanticLabel});

  final Widget child;

  /// Read out in place of the empty shapes: "Loading".
  final String? semanticLabel;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final still = AppMotion.reduced(context);
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: widget.semanticLabel != null,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: _BoneSweep(
          animation: still ? null : _sweep,
          base: tokens.skeleton,
          highlight: tokens.skeletonHighlight,
          rtl: rtl,
          child: widget.child,
        ),
      ),
    );
  }
}

/// What the bones below paint with. They repaint on each tick by themselves;
/// nothing is rebuilt.
class _BoneSweep extends InheritedWidget {
  const _BoneSweep({
    required this.animation,
    required this.base,
    required this.highlight,
    required this.rtl,
    required super.child,
  });

  final Animation<double>? animation;
  final Color base;
  final Color highlight;
  final bool rtl;

  @override
  bool updateShouldNotify(_BoneSweep old) =>
      old.animation != animation || old.base != base || old.highlight != highlight || old.rtl != rtl;
}

/// One grey shape of a skeleton: a line of text, a thumbnail, a button.
class AppBone extends StatelessWidget {
  const AppBone({super.key, this.width, this.height = 12.0, this.radius = 6.0}) : widthFactor = null;

  const AppBone.circle(double size, {super.key}) : width = size, height = size, radius = size / 2, widthFactor = null;

  /// Part of the width there is, for lines of different lengths.
  const AppBone.fraction(double this.widthFactor, {super.key, this.height = 12.0, this.radius = 6.0}) : width = null;

  final double? width;
  final double height;
  final double radius;
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    final sweep = context.dependOnInheritedWidgetOfExactType<_BoneSweep>();
    final tokens = context.appTokens;
    final bone = SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BonePainter(
          animation: sweep?.animation,
          base: sweep?.base ?? tokens.skeleton,
          highlight: sweep?.highlight ?? tokens.skeletonHighlight,
          rtl: sweep?.rtl ?? false,
          radius: radius,
          screenWidth: MediaQuery.sizeOf(context).width,
          bone: context,
        ),
      ),
    );
    if (widthFactor == null) return bone;
    return FractionallySizedBox(widthFactor: widthFactor, alignment: AlignmentDirectional.centerStart, child: bone);
  }
}

class _BonePainter extends CustomPainter {
  _BonePainter({
    required this.animation,
    required this.base,
    required this.highlight,
    required this.rtl,
    required this.radius,
    required this.screenWidth,
    required this.bone,
  }) : super(repaint: animation);

  final Animation<double>? animation;
  final Color base;
  final Color highlight;
  final bool rtl;
  final double radius;
  final double screenWidth;

  /// To find where on the screen this one is, so that the light crosses all
  /// of them as one beam.
  final BuildContext bone;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = base;
    final animation = this.animation;
    if (animation != null && bone.mounted) {
      final box = bone.findRenderObject();
      final x = box is RenderBox && box.attached ? box.localToGlobal(Offset.zero).dx : 0.0;
      const beam = 220.0;
      final travel = (rtl ? 1 - animation.value : animation.value) * (screenWidth + beam * 2) - beam;
      paint.shader = LinearGradient(
        colors: [base, highlight, base],
      ).createShader(Rect.fromLTWH(travel - x - beam / 2, 0, beam, size.height));
    }
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_BonePainter old) =>
      old.animation != animation || old.base != base || old.highlight != highlight || old.radius != radius || old.rtl != rtl;
}

/// The rows of a grouped list before they come: the same height and the same
/// surface, so nothing jumps when they do.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({super.key, this.count = 6, this.hasLeading = true, this.hasTrailing = true});

  final int count;
  final bool hasLeading;
  final bool hasTrailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          GroupedTile(
            isFirst: i == 0,
            isLast: i == count - 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14.0),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  if (hasLeading) const AppBone(width: 46.0, height: 46.0, radius: 13.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm + 2.0,
                      children: [
                        // Of different lengths, as names are.
                        AppBone.fraction(.5 + (i % 3) * .14, height: 13.0),
                        AppBone.fraction(.32 + (i % 2) * .16, height: 10.0),
                      ],
                    ),
                  ),
                  if (hasTrailing) const AppBone(width: 52.0, height: 10.0),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
