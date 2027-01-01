import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DocumentTabs extends StatefulWidget {
  const DocumentTabs({super.key});
  @override
  State<DocumentTabs> createState() => _DocumentTabsState();
}

class _DocumentTabsState extends State<DocumentTabs> {
  final open = ['Packing list', 'Route', 'Costs'];
  String? shown = 'Packing list';
  int made = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: Fluent2TabView<String>(
      semanticLabel: 'Open notes',
      tabs: [
        for (final name in open)
          Fluent2TabViewItem(
            name,
            name,
            icon: const Icon(Fluent2Icons.document),
          ),
      ],
      selected: shown,
      onChanged: (name) => setState(() => shown = name),
      onClose: (name, next) => setState(() {
        open.remove(name);
        shown = next;
      }),
      onReorder: (from, to) =>
          setState(() => open.insert(to, open.removeAt(from))),
      onAdd: () => setState(() {
        shown = 'Note ${++made}';
        open.add(shown!);
      }),
      child: Center(
        child: Text(shown == null ? 'No note is open.' : 'The note "$shown"'),
      ),
    ),
  );
}
