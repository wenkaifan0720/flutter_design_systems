import 'package:civic_ui/civic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: CivicSplitView(
      semanticLabel: 'Files and Notes',
      minFirst: 120,
      minSecond: 120,
      first: const Padding(padding: EdgeInsets.all(16), child: Text('Files')),
      second: const Padding(padding: EdgeInsets.all(16), child: Text('Notes')),
    ),
  );
}
