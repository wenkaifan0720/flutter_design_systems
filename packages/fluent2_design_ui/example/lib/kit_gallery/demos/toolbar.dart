/// Fluent 2's toolbar: a file's commands with a divider and toggles,
/// labelled commands, a button with a menu and what is always under More,
/// its groups (commands that belong together, toggles
/// of one choice and of any number), its three sizes, the overflow menu
/// when the row runs out, and standing vertical; and the divider in its
/// appearances, with a label at its three alignments and standing
/// vertical.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

/// Holds a live value for a specimen: [builder] draws the control with the
/// value and the setter it hands the control.
class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

Widget kitToolbarDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Toolbar and divider',
  sections: [
    kitSection('A file\'s commands', children: [kitSpecimenToolbarFile()]),
    kitSection('Labelled', children: [kitSpecimenToolbarLabelled()]),
    kitSection(
      'A menu, shortcuts and what is always under More',
      children: [kitSpecimenToolbarMenus()],
    ),
    kitSection('A group of commands', children: [kitSpecimenToolbarGroup()]),
    kitSection(
      'One choice of several',
      children: [kitSpecimenToolbarRadioGroup()],
    ),
    kitSection(
      'Toggles of any number',
      children: [kitSpecimenToolbarToggleGroup()],
    ),
    for (final size in Fluent2ToolbarSize.values)
      kitSection(
        'Size ${kitSay(size).toLowerCase()}',
        children: [_toolbar(size: size)],
      ),
    kitSection(
      'Overflowing into More',
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: 200, child: _toolbar(more: true)),
        ),
      ],
    ),
    kitSection(
      'Vertical',
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _toolbar(vertical: true),
        ),
      ],
    ),
    kitSection('Divider appearances', children: [kitSpecimenDividers()]),
    kitSection('Divider labels', children: [kitSpecimenDividerLabels()]),
    kitSection(
      'Vertical divider',
      children: [
        const SizedBox(
          height: 40,
          child: Row(
            spacing: Fluent2Spacing.m,
            children: [
              Text('Files'),
              Fluent2Divider(vertical: true),
              Text('Chat'),
              Fluent2Divider(
                vertical: true,
                appearance: Fluent2DividerAppearance.brand,
              ),
              Text('Calendar'),
            ],
          ),
        ),
      ],
    ),
  ],
);

/// Whether the file is pinned and whether it is a favourite.
typedef _Marks = ({bool pinned, bool starred});

const _Marks _start = (pinned: true, starred: false);

/// A document's commands: New and Upload, a divider, the Pin and
/// Favourite toggles over [marks], then (with [more]) Share, Download and
/// Delete. [labels] shows the commands' words.
List<Fluent2ToolbarItem> _commands(
  _Marks marks,
  ValueChanged<_Marks> set, {
  bool more = false,
  bool labels = false,
}) => [
  Fluent2ToolbarItem.button(
    icon: Fluent2Icon(Fluent2Icons.add),
    label: 'New',
    showLabel: labels,
    onPressed: () {},
  ),
  Fluent2ToolbarItem.button(
    icon: Fluent2Icon(Fluent2Icons.arrowUpload),
    label: 'Upload',
    showLabel: labels,
    onPressed: () {},
  ),
  const Fluent2ToolbarItem.divider(),
  Fluent2ToolbarItem.toggle(
    icon: Fluent2Icon(Fluent2Icons.pin),
    checkedIcon: Fluent2Icon(Fluent2Icons.pinFilled),
    label: 'Pin',
    checked: marks.pinned,
    onChanged: (v) => set((pinned: v, starred: marks.starred)),
  ),
  Fluent2ToolbarItem.toggle(
    icon: Fluent2Icon(Fluent2Icons.star),
    checkedIcon: Fluent2Icon(Fluent2Icons.starFilled),
    label: 'Favourite',
    checked: marks.starred,
    onChanged: (v) => set((pinned: marks.pinned, starred: v)),
  ),
  if (more) ...[
    Fluent2ToolbarItem.button(
      icon: Fluent2Icon(Fluent2Icons.share),
      label: 'Share',
      onPressed: () {},
    ),
    Fluent2ToolbarItem.button(
      icon: Fluent2Icon(Fluent2Icons.arrowDownload),
      label: 'Download',
      onPressed: () {},
    ),
    Fluent2ToolbarItem.button(
      icon: Fluent2Icon(Fluent2Icons.delete),
      label: 'Delete',
      onPressed: () {},
    ),
  ],
];

/// A live toolbar over a document, for the demo's bands.
Widget _toolbar({
  Fluent2ToolbarSize size = Fluent2ToolbarSize.medium,
  bool vertical = false,
  bool more = false,
}) => _Live<_Marks>(
  _start,
  (marks, set) => Fluent2Toolbar(
    size: size,
    vertical: vertical,
    semanticLabel: 'File commands',
    items: _commands(marks, set, more: more),
  ),
);

// --- Specimens --------------------------------------------------------------

Widget kitSpecimenToolbarFile() => _Live<_Marks>(
  _start,
  (marks, set) => Fluent2Toolbar(
    semanticLabel: 'File commands',
    items: _commands(marks, set, more: true),
  ),
);

Widget kitSpecimenToolbarLabelled() => _Live<_Marks>(
  _start,
  (marks, set) => Fluent2Toolbar(
    semanticLabel: 'File commands',
    items: _commands(marks, set, labels: true),
  ),
);

Widget kitSpecimenToolbarMenus() => _Live<bool>(
  true,
  (byName, set) => Fluent2Toolbar(
    semanticLabel: 'Files',
    items: [
      Fluent2ToolbarItem.menu(
        icon: Fluent2Icon(Fluent2Icons.add),
        label: 'New',
        showLabel: true,
        entries: [
          RawMenuEntry(label: 'Folder', onPressed: () {}),
          RawMenuEntry(label: 'Document', onPressed: () {}),
        ],
      ),
      const Fluent2ToolbarItem.divider(),
      Fluent2ToolbarItem.button(
        icon: Fluent2Icon(Fluent2Icons.copy),
        label: 'Copy',
        shortcut: 'Ctrl+C',
        onPressed: () {},
      ),
      Fluent2ToolbarItem.button(
        icon: Fluent2Icon(Fluent2Icons.delete),
        label: 'Delete',
        shortcut: 'Del',
        onPressed: () {},
      ),
    ],
    moreEntries: [
      RawMenuEntry(
        label: 'Sort by',
        leading: Fluent2Icon(Fluent2Icons.arrowSort),
        children: [
          for (final name in [true, false])
            RawMenuEntry(
              label: name ? 'Name' : 'Date',
              checked: byName == name,
              isRadio: true,
              onPressed: () => set(name),
            ),
        ],
      ),
    ],
  ),
);

Widget kitSpecimenToolbarGroup() => Wrap(
  spacing: Fluent2Spacing.m,
  runSpacing: Fluent2Spacing.s,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    Fluent2ToolbarGroup(
      semanticLabel: 'Share',
      items: [
        Fluent2ToolbarItem.button(
          icon: Fluent2Icon(Fluent2Icons.link),
          label: 'Copy link',
          onPressed: () {},
        ),
        Fluent2ToolbarItem.button(
          icon: Fluent2Icon(Fluent2Icons.mail),
          label: 'Email',
          onPressed: () {},
        ),
        Fluent2ToolbarItem.button(
          icon: Fluent2Icon(Fluent2Icons.chat),
          label: 'Send in chat',
          onPressed: () {},
        ),
      ],
    ),
    Fluent2ToolbarGroup(
      semanticLabel: 'Arrange',
      items: [
        Fluent2ToolbarItem.button(
          icon: Fluent2Icon(Fluent2Icons.arrowSort),
          label: 'Sort',
          showLabel: true,
          onPressed: () {},
        ),
        Fluent2ToolbarItem.button(
          icon: Fluent2Icon(Fluent2Icons.filter),
          label: 'Filter',
          showLabel: true,
          onPressed: () {},
        ),
      ],
    ),
  ],
);

Widget kitSpecimenToolbarRadioGroup() => _Live<Set<String>>(
  const {'list'},
  (layout, set) => Fluent2ToolbarToggleGroup<String>(
    semanticLabel: 'Layout',
    toggles: const [
      Fluent2ToolbarToggle(
        'list',
        icon: Fluent2Icon(Fluent2Icons.list),
        label: 'List',
      ),
      Fluent2ToolbarToggle(
        'grid',
        icon: Fluent2Icon(Fluent2Icons.grid),
        label: 'Tiles',
      ),
      Fluent2ToolbarToggle(
        'board',
        icon: Fluent2Icon(Fluent2Icons.board),
        label: 'Board',
      ),
    ],
    selected: layout,
    onSelectionChanged: set,
  ),
);

Widget kitSpecimenToolbarToggleGroup() => _Live<Set<String>>(
  const {'flagged'},
  (shown, set) => Fluent2ToolbarToggleGroup<String>(
    semanticLabel: 'Show',
    multiSelectionEnabled: true,
    toggles: const [
      Fluent2ToolbarToggle(
        'flagged',
        icon: Fluent2Icon(Fluent2Icons.flag),
        label: 'Flagged',
        showLabel: true,
      ),
      Fluent2ToolbarToggle(
        'mentions',
        icon: Fluent2Icon(Fluent2Icons.mail),
        label: 'Mentions',
        showLabel: true,
      ),
      Fluent2ToolbarToggle(
        'files',
        icon: Fluent2Icon(Fluent2Icons.attach),
        label: 'With files',
        showLabel: true,
      ),
    ],
    selected: shown,
    onSelectionChanged: set,
  ),
);

Widget kitSpecimenDividers() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.l,
  children: [
    for (final appearance in Fluent2DividerAppearance.values)
      Fluent2Divider(label: Text(kitSay(appearance)), appearance: appearance),
  ],
);

Widget kitSpecimenDividerLabels() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.l,
  children: [
    Fluent2Divider(label: Text('Today'), align: Fluent2DividerAlign.start),
    Fluent2Divider(label: Text('Yesterday')),
    Fluent2Divider(label: Text('Last week'), align: Fluent2DividerAlign.end),
    Fluent2Divider(inset: true),
  ],
);
