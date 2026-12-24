import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// Gives way a little under the finger. For the few things meant to be
/// pressed, such as a button; a list's rows keep the ink alone.
class AppPressable extends StatefulWidget {
  const AppPressable({super.key, required this.child, this.enabled = true, this.scale = 0.98});

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    // Only listens: the tap itself belongs to the child.
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && widget.enabled && !AppMotion.reduced(context) ? widget.scale : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.enter,
        child: widget.child,
      ),
    );
  }
}
