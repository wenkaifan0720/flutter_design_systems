// The docs site's resizable panels example for Minimal (docs/resizable-panels/minimal/), as it is shown there.
import 'package:minimal_ui/minimal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: MinimalResizable(
        minFirst: 88,
        minSecond: 88,
        handle: true,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
