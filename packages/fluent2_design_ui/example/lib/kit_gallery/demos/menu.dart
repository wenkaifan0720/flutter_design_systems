/// Fluent 2's menu: [Fluent2Menu.show] dropping a file's commands from its
/// more button and the menu button's sort order with its checks, and the
/// same popover drawn in place (glyphs, shortcuts, a divider, Delete in
/// the danger ink; a group header over checkable items).
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

List<Fluent2MenuItem<String>> get _fileCommands => [
  Fluent2MenuItem('open', kitW('Open'), icon: Fluent2Icon(Fluent2Icons.open)),
  Fluent2MenuItem(
    'rename',
    kitW('Rename'),
    icon: Fluent2Icon(Fluent2Icons.edit),
    secondary: 'F2',
  ),
  Fluent2MenuItem(
    'copy',
    kitW('Copy link'),
    icon: Fluent2Icon(Fluent2Icons.link),
  ),
  Fluent2MenuItem(
    'move',
    kitW('Move to'),
    icon: Fluent2Icon(Fluent2Icons.folder),
    children: [
      Fluent2MenuItem('reports', kitW('Reports')),
      Fluent2MenuItem('archive', kitW('Archive')),
    ],
  ),
  Fluent2MenuItem(
    'delete',
    kitW('Delete'),
    icon: Fluent2Icon(Fluent2Icons.delete),
    danger: true,
    divider: true,
  ),
];

List<Fluent2MenuItem<String>> _sortBy(String current) => [
  for (final (id, label) in const [
    ('name', 'Name'),
    ('modified', 'Modified'),
    ('size', 'File size'),
  ])
    Fluent2MenuItem(id, kitW(label), checked: id == current),
];

/// The words each command and order shows, by its id.
const Map<String, String> _said = {
  'open': 'Open',
  'rename': 'Rename',
  'copy': 'Copy link',
  'reports': 'Reports',
  'archive': 'Archive',
  'delete': 'Delete',
  'name': 'Name',
  'modified': 'Modified',
  'size': 'File size',
};

Widget kitMenuDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Menu',
  sections: [
    kitSection('Opened from a control', children: [const _Open()]),
    kitSection('In place', children: [kitSpecimenMenuFile()]),
    kitSection('Checkable, under a header', children: [kitSpecimenMenuSort()]),
    kitSection('Menu bar', children: [const _Bar()]),
  ],
);

class _Open extends StatefulWidget {
  const _Open();

  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  String _sort = 'modified';
  String? _last;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Fluent2Spacing.s,
      children: [
        kitRow([
          Builder(
            builder: (anchor) => Fluent2IconButton(
              Fluent2Icon(Fluent2Icons.moreHorizontal),
              semanticLabel: kitW('More options'),
              onPressed: () async {
                final picked = await Fluent2Menu.show<String>(
                  anchor,
                  items: _fileCommands,
                );
                if (picked != null) setState(() => _last = picked);
              },
            ),
          ),
          Builder(
            builder: (anchor) => Fluent2MenuButton(
              icon: Fluent2Icon(Fluent2Icons.arrowSort),
              onPressed: () async {
                final picked = await Fluent2Menu.show<String>(
                  anchor,
                  title: kitW('Sort by'),
                  items: _sortBy(_sort),
                );
                if (picked != null) setState(() => _sort = picked);
              },
              child: Text(kitW('Sort')),
            ),
          ),
        ]),
        Text(
          kitArabic
              ? 'الفرز حسب ${kitW(_said[_sort]!)}'
                    '${_last == null ? '' : ' · آخر أمر: ${kitW(_said[_last]!)}'}'
              : 'Sorted by $_sort${_last == null ? '' : ' · last: $_last'}',
          style: t.caption1.c(t.textSecondary),
        ),
      ],
    );
  }
}

/// The menus of an app: a menu in a menu, shortcuts, one of several and a
/// command that is on.
class _Bar extends StatefulWidget {
  const _Bar();

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  String _sort = 'modified';
  bool _preview = true;

  @override
  Widget build(BuildContext context) => Fluent2MenuBar(
    menus: [
      RawMenuEntry(
        label: kitW('File'),
        accessKey: 'F',
        children: [
          RawMenuEntry(
            label: kitW('Rename'),
            shortcut: 'F2',
            leading: Fluent2Icon(Fluent2Icons.edit),
            onPressed: () {},
          ),
          RawMenuEntry(
            label: kitW('Move to'),
            leading: Fluent2Icon(Fluent2Icons.folder),
            children: [
              for (final folder in ['Reports', 'Archive'])
                RawMenuEntry(label: kitW(folder), onPressed: () {}),
            ],
          ),
          const RawMenuEntry.divider(),
          RawMenuEntry(
            label: kitW('Delete'),
            leading: Fluent2Icon(Fluent2Icons.delete),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
      ),
      RawMenuEntry(
        label: kitW('View'),
        accessKey: 'V',
        children: [
          RawMenuEntry(
            label: kitW('Sort by'),
            children: [
              for (final item in _sortBy(_sort))
                RawMenuEntry(
                  label: item.label,
                  checked: item.checked,
                  isRadio: true,
                  onPressed: () => setState(() => _sort = item.value),
                ),
            ],
          ),
          const RawMenuEntry.divider(),
          RawMenuEntry(
            label: kitW('Preview'),
            checked: _preview,
            onPressed: () => setState(() => _preview = !_preview),
          ),
        ],
      ),
    ],
  );
}

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// A file's commands: glyphs, Rename's shortcut, Delete under a divider in
/// the danger ink.
Widget kitSpecimenMenuFile() => Align(
  alignment: AlignmentDirectional.centerStart,
  child: Fluent2Menu<String>(items: _fileCommands, onSelected: (_) {}),
);

/// The sort order under its group header, Modified checked.
Widget kitSpecimenMenuSort() => Align(
  alignment: AlignmentDirectional.centerStart,
  child: Fluent2Menu<String>(
    title: Text(kitW('Sort by')),
    items: _sortBy('modified'),
    onSelected: (_) {},
  ),
);
