import 'package:civic_ui/civic_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicMenu<String>(
        semanticLabel: 'Sort order',
        items: const [
          CivicMenuItem(value: 'Name', label: 'Name'),
          CivicMenuItem(value: 'Date', label: 'Date'),
        ],
        onSelected: (next) => setState(() => order = next),
        builder: (context, anchor) => CivicButton.secondary(
          expand: false,
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      Text('Sort order: $order'),
    ],
  );
}
