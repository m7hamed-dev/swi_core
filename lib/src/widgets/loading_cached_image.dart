import 'package:material_ui/material_ui.dart';
import 'package:swi_core/src/design/app_spinner.dart';

class LoadingCachedImage extends StatelessWidget {
  const LoadingCachedImage({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: AppSpinner(size: 24.0));
}
