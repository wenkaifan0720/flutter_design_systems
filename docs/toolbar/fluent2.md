# Toolbar in Fluent

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/fluent2.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) for the title and the actions of a page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Format a note

Tools that don’t fit go into a menu behind the More button at the end, before what you give it as `moreEntries`. Resting the mouse on a tool without its label shows the label, and the shortcut after it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Fluent2Toolbar(
        semanticLabel: 'Text formatting',
        items: [
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textBold),
            label: 'Bold',
            checked: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textItalic),
            label: 'Italic',
            checked: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textUnderline),
            label: 'Underline',
            checked: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          const Fluent2ToolbarItem.divider(),
          Fluent2ToolbarItem.button(
            icon: const Fluent2Icon(Fluent2Icons.textClearFormatting),
            label: 'Clear formatting',
            showLabel: true,
            onPressed: () => setState(() => bold = italic = underline = false),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: FormatNote()),
  ),
);
```

## The commands of an app

Tools that don’t fit go into a menu behind the More button at the end, before what you give it as `moreEntries`. Resting the mouse on a tool without its label shows the label, and the shortcut after it.

```dart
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

void main() => runApp(
  const Fluent2App(
    home: Center(child: AppCommands()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader; "Toolbar" in the app's language when null.
- `items`: The buttons, toggles and dividers, in order.
- `moreEntries`: What is always in the menu of the More button at the end, for commands that are used less.
- `size`: The space around the buttons.
- `vertical`: Whether they are one below the other.

API: [Fluent2Toolbar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Toolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
