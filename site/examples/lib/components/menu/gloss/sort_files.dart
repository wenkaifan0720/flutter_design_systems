import 'package:gloss_ui/gloss_ui.dart';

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
    children: [
      GlossMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            GlossMenuItem(
              label: Text(sort),
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            GlossButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
