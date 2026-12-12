import 'package:swi_core/src/constants/app_icons.dart';
import 'package:material_ui/material_ui.dart';

class EmptyImage extends StatelessWidget {
  const EmptyImage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(AppIcons.image, color: Color.fromARGB(255, 16, 17, 50));
  }
}
