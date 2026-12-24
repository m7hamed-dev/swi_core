import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/constants/app_typography.dart';
import 'package:swi_core/src/design/app_metrics.dart';
import 'package:swi_core/src/design/app_tone.dart';

/// A passing message at the top of the screen: saved, sent, refused. On a
/// phone it is under the title bar, whose back button stays in reach.
///
/// A plain card with the tone in its icon alone. It stays long enough to be
/// read, longer when it carries bad news or a button, waits under a mouse,
/// and goes with a tap or a swipe up. A new one takes the last one's place.
class AppToast {
  const AppToast._();

  static OverlayEntry? _current;

  /// Shows [message], already translated. Does nothing on a context with no
  /// overlay above it.
  static void show(
    BuildContext context, {
    required String message,
    AppTone tone = AppTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    dismiss();
    final hasAction = actionLabel != null && onAction != null;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _Toast(
        message: message,
        tone: tone,
        actionLabel: hasAction ? actionLabel : null,
        onAction: hasAction ? onAction : null,
        duration: duration ?? _readingTime(message, tone, hasAction),
        onGone: () => _remove(entry),
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  /// Takes away the one on screen, at once.
  static void dismiss() {
    final current = _current;
    if (current != null) _remove(current);
  }

  static void _remove(OverlayEntry entry) {
    // Only the current one is still in an overlay; one that was replaced has
    // been here already.
    if (!identical(_current, entry)) return;
    _current = null;
    entry
      ..remove()
      ..dispose();
  }

  static Duration _readingTime(String message, AppTone tone, bool hasAction) {
    final serious = tone == AppTone.error || tone == AppTone.warning;
    final base = hasAction
        ? 6000
        : serious
        ? 4500
        : 3000;
    // A long sentence from the server takes longer to read.
    return Duration(milliseconds: base + (message.length > 60 ? 1500 : 0));
  }
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.onGone,
  });

  final String message;
  final AppTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onGone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
    reverseDuration: AppMotion.medium,
  );
  late final Animation<double> _curve = CurvedAnimation(parent: _shown, curve: AppMotion.enter, reverseCurve: AppMotion.exit);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    AppMotion.reduced(context) ? _shown.value = 1.0 : _shown.forward();
    _wait();
  }

  void _wait() => _timer = Timer(widget.duration, _leave);

  Future<void> _leave() async {
    _timer?.cancel();
    if (!mounted) return;
    if (!AppMotion.reduced(context)) await _shown.reverse();
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final color = widget.tone.color(tokens);
    final titleBar = AppScreen.of(context) == AppScreen.phone ? kToolbarHeight : 0.0;
    return Positioned(
      top: MediaQuery.viewPaddingOf(context).top + titleBar + AppSpacing.sm,
      left: AppSpacing.md,
      right: AppSpacing.md,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460.0),
          child: FadeTransition(
            opacity: _curve,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, -.5), end: Offset.zero).animate(_curve),
              child: MouseRegion(
                onEnter: (_) => _timer?.cancel(),
                onExit: (_) => _wait(),
                child: GestureDetector(
                  onTap: _leave,
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) < 0) _leave();
                  },
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.surfaceRaised,
                        borderRadius: AppRadii.cardAll,
                        border: Border.all(color: tokens.border),
                        boxShadow: AppShadows.floating(tokens),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            spacing: AppSpacing.md,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(color: tokens.container(color), shape: BoxShape.circle),
                                child: SizedBox.square(
                                  dimension: 36.0,
                                  child: Icon(widget.tone.icon, size: AppIconSize.medium, color: color),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  maxLines: 5,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label.copyWith(color: tokens.text),
                                ),
                              ),
                              if (widget.actionLabel != null)
                                TextButton(
                                  onPressed: () {
                                    widget.onAction?.call();
                                    _leave();
                                  },
                                  child: Text(widget.actionLabel!),
                                ),
                            ],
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
