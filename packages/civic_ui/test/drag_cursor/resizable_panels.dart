// The docs site's resizable panels example for Civic (docs/resizable-panels/civic/), as it is shown there.
import 'package:civic_ui/civic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 220,
    child: CivicSplitView(
      semanticLabel: 'Files and Notes',
      minFirst: 120,
      minSecond: 120,
      first: Padding(padding: EdgeInsets.all(16), child: Text('Files')),
      second: Padding(padding: EdgeInsets.all(16), child: Text('Notes')),
    ),
  );
}
