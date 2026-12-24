import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/design/app_metrics.dart';

/// The one spinner: a thin ring in the brand colour, or in [color] on a
/// button. There were a grey iOS wheel and a thick Material ring, at six
/// sizes. For a whole page or a list, a skeleton says more.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 20.0, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: size < 24.0 ? 2.0 : 2.6,
        strokeCap: StrokeCap.round,
        color: color ?? context.appTokens.primaryText,
      ),
    );
  }
}
