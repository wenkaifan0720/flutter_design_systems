import 'package:windows_95_ui/windows_95_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Win95SplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Win95List(children: [Win95ListTile(title: Text('Files'))]),
        second: Win95List(children: [Win95ListTile(title: Text('Notes'))]),
      ),
    ),
  );
}
