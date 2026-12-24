import 'package:flutter/widgets.dart';
import 'package:swi_core/src/constants/app_icons.dart';
import 'package:swi_core/src/constants/app_tokens.dart';

/// What a message is about, which picks its colour and its icon. One mapping
/// for the messages, the notices, the questions and the full-page states, so
/// that amber means "take care" wherever it is.
enum AppTone {
  neutral,
  info,
  success,
  warning,
  error;

  Color color(AppTokens tokens) => switch (this) {
    neutral => tokens.textMuted,
    info => tokens.primaryText,
    success => tokens.success,
    warning => tokens.warning,
    error => tokens.error,
  };

  IconData get icon => switch (this) {
    neutral || info => AppIcons.info,
    success => AppIcons.checkCircle,
    warning => AppIcons.warning,
    error => AppIcons.error,
  };
}
