import 'package:frosted_ui/frosted_ui.dart';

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
      Builder(
        builder: (anchor) => FrostedButton(
          onPressed: () async {
            final sort = await FrostedMenu.show<String>(
              anchor,
              semanticLabel: 'Sort files',
              items: const [
                FrostedMenuItem('Name', Text('Name')),
                FrostedMenuItem('Date', Text('Date')),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
