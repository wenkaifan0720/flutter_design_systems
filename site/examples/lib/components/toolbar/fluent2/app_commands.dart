import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AppCommands extends StatefulWidget {
  const AppCommands({super.key});

  @override
  State<AppCommands> createState() => _AppCommandsState();
}

class _AppCommandsState extends State<AppCommands> {
  List<String> files = ['Tent', 'Maps', 'Food'];
  bool byName = false;

  void add(String name) =>
      setState(() => files = [...files, '$name ${files.length + 1}']);

  void removeLast() => setState(() => files = [...files]..removeLast());

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Fluent2Toolbar(
        semanticLabel: 'Files',
        items: [
          Fluent2ToolbarItem.menu(
            icon: const Fluent2Icon(Fluent2Icons.add),
            label: 'New',
            showLabel: true,
            entries: [
              RawMenuEntry(label: 'Folder', onPressed: () => add('Folder')),
              RawMenuEntry(label: 'Note', onPressed: () => add('Note')),
            ],
          ),
          const Fluent2ToolbarItem.divider(),
          Fluent2ToolbarItem.button(
            icon: const Fluent2Icon(Fluent2Icons.delete),
            label: 'Remove the last',
            onPressed: files.isEmpty ? null : removeLast,
          ),
        ],
        moreEntries: [
          for (final name in [true, false])
            RawMenuEntry(
              label: name ? 'Sort by name' : 'Newest last',
              checked: byName == name,
              isRadio: true,
              onPressed: () => setState(() => byName = name),
            ),
        ],
      ),
      const SizedBox(height: 16),
      for (final file in byName ? ([...files]..sort()) : files) Text(file),
    ],
  );
}
