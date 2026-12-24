import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// One choice of an [AppSegmented].
@immutable
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;

  /// Already translated.
  final String label;
  final IconData? icon;
}

/// Two to four choices side by side, one always taken: a language, a kind of
/// number. For more, or for views that come and go, there are pill tabs.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;

  /// 36 points instead of 44, for a bar used with a mouse.
  final bool compact;

  static const double _gap = 4.0;
  static const double _padding = AppSpacing.sm;
  static const double _iconGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    return Container(
      height: compact ? 36.0 : 44.0,
      padding: const EdgeInsets.all(_gap),
      decoration: BoxDecoration(color: tokens.surfaceAlt, borderRadius: AppRadii.controlAll),
      child: LayoutBuilder(
        builder: (context, box) {
          final widths = _widths(context, box.maxWidth);
          return Row(
            children: [
              for (final (index, segment) in segments.indexed)
                SizedBox(width: widths[index], child: _segment(context, tokens, segment)),
            ],
          );
        },
      ),
    );
  }

  /// How the bar is shared out: equally while every label fits its share, by
  /// the labels' own lengths when one does not. In equal shares one long
  /// label was drawn smaller than the ones beside it.
  List<double> _widths(BuildContext context, double available) {
    final equal = available / segments.length;
    final natural = [for (final segment in segments) _naturalWidth(context, segment)];
    if (natural.every((width) => width <= equal)) return List.filled(segments.length, equal);

    final total = natural.fold(0.0, (sum, width) => sum + width);
    if (total <= available) {
      final spare = (available - total) / segments.length;
      return [for (final width in natural) width + spare];
    }
    // Not even so: all of them shrink by the same measure.
    final margins = _padding * 2 * segments.length;
    if (available <= margins) return List.filled(segments.length, equal);
    final scale = (available - margins) / (total - margins);
    return [for (final width in natural) (width - _padding * 2) * scale + _padding * 2];
  }

  double _naturalWidth(BuildContext context, AppSegment<T> segment) {
    final text = TextPainter(
      // As [Text] paints it, and as wide as it gets: chosen, in a heavier face.
      text: TextSpan(
        text: segment.label,
        style: DefaultTextStyle.of(context).style.merge(_labelStyle(context.appTokens, isSelected: true)),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = text.width.ceilToDouble();
    text.dispose();
    return width + _padding * 2 + (segment.icon == null ? 0.0 : AppIconSize.small + _iconGap);
  }

  TextStyle _labelStyle(AppTokens tokens, {required bool isSelected}) => AppTypography.label.copyWith(
    fontSize: compact ? 13.0 : null,
    color: isSelected ? tokens.text : tokens.textMuted,
    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
  );

  Widget _segment(BuildContext context, AppTokens tokens, AppSegment<T> segment) {
    final isSelected = segment.value == selected;
    final isDark = identical(tokens, AppTokens.dark);
    final ink = isSelected ? tokens.primaryText : tokens.textMuted;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isSelected ? null : () => onSelected(segment.value),
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.medium),
          curve: AppMotion.enter,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          decoration: BoxDecoration(
            color: isSelected ? (isDark ? tokens.surfaceRaised : tokens.surface) : Colors.transparent,
            // Follows the track's own corner, a gap further in.
            borderRadius: const BorderRadius.all(Radius.circular(AppRadii.control - _gap)),
            boxShadow: isSelected ? AppShadows.card(tokens) : null,
          ),
          // The last resort: smaller, rather than losing a word.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _iconGap,
              children: [
                if (segment.icon != null) Icon(segment.icon, size: AppIconSize.small, color: ink),
                Text(segment.label, style: _labelStyle(tokens, isSelected: isSelected)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
