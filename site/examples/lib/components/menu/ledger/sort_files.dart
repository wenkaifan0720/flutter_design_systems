import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerMenuAnchor<String>(
        semanticLabel: 'Sort files',
        value: order,
        onChanged: (sort) => setState(() => order = sort),
        items: [
          for (final sort in ['Name', 'Date'])
            LedgerMenuItem(value: sort, label: sort),
        ],
        anchor: (_, menu) =>
            LedgerButton(Text('Sort files'), onPressed: menu.toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
