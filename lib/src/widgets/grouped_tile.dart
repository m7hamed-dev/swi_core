import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_tokens.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// One row of a grouped list: rows share one surface, a hairline between
/// them, its corners round at the group's two ends. In place of a bordered
/// card for each row.
///
/// A tile on its own, rather than a widget around them all, so a long list
/// still builds only what is on screen.
class GroupedTile extends StatelessWidget {
  const GroupedTile({
    super.key,
    required this.child,
    this.isFirst = true,
    this.isLast = true,
    this.onTap,
    this.onLongPress,
    this.color,
    this.padding = defaultPadding,
  });

  final Widget child;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// The surface, when the row is picked.
  final Color? color;
  final EdgeInsetsGeometry padding;

  static const radius = Radius.circular(AppRadii.card);
  static const defaultPadding = EdgeInsets.symmetric(horizontal: 16.0);

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(Theme.of(context).brightness);
    final shape = BorderRadius.vertical(top: isFirst ? radius : Radius.zero, bottom: isLast ? radius : Radius.zero);
    return Material(
      color: color ?? tokens.surface,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: padding,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: isFirst ? null : Border(top: BorderSide(color: tokens.border.withValues(alpha: .7))),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Where a card sits in its group, so it rounds only its own corners. One
/// shown on its own has none, and rounds them all.
class GroupScope extends InheritedWidget {
  const GroupScope({super.key, required this.isFirst, required this.isLast, required super.child});

  final bool isFirst;
  final bool isLast;

  static GroupScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<GroupScope>();

  @override
  bool updateShouldNotify(GroupScope oldWidget) => oldWidget.isFirst != isFirst || oldWidget.isLast != isLast;
}
