# Toolbar: `Fluent2Toolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`Fluent2ToolbarGroup`](button-group.md) for two to four buttons.
- [`Fluent2MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`Fluent2AppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`Fluent2Toolbar(…)`

- `required List<Fluent2ToolbarItem> items`: The buttons, toggles and dividers, in order.
- `List<RawMenuEntry> moreEntries = const []`: What is always in the menu of the More button at the end, for commands that are used less.
- `Fluent2ToolbarSize size = Fluent2ToolbarSize.medium`: The space around the buttons.
- `bool vertical = false`: Whether they are one below the other.
- `String? semanticLabel`: The name for a screen reader; "Toolbar" in the app's language when null.

## Its pieces

`Fluent2Icon(icon, …)`: A Fluent icon that can be drawn filled.

- `IconData icon`: The regular icon.
- `IconData? filled`: The filled icon; Fluent's own for `icon` when null.
- `double? size`: The size; the `IconTheme`'s when null.
- `Color? color`: The colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader; when null it is left out, which is right beside a visible label.

`Fluent2ToolbarItem.button(…)`: A button, a toggle, a button with a menu or a divider in a `Fluent2Toolbar` or a `Fluent2ToolbarGroup`.

- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required Widget icon`: The icon; null for a divider.
- `required String label`: The label, shown with `showLabel`, and the name for a screen reader.
- `required VoidCallback? onPressed`: Called when a button is pressed; null disables it.
- `bool showLabel = false`: Whether the label is shown after the icon.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S", shown in the tooltip and in the menu of a toolbar without room for the button.
- `String? tooltip`: The tooltip, for more than the `label` says; null shows the label of an item that shows only its icon, and the `shortcut`.

`Fluent2ToolbarItem.toggle(…)`: A button that is on or off, with `icon`. Also takes `required bool checked`, `required ValueChanged<bool>? onChanged`, `Widget? checkedIcon`. Without `onPressed`.

`Fluent2ToolbarItem.menu(…)`: A button that opens a menu with `entries`, with `icon`. Also takes `required List<RawMenuEntry> entries`. Without `onPressed`, `shortcut`.

`Fluent2ToolbarItem.divider(…)`: A line between two groups of buttons. Without `icon`, `label`, `onPressed`, `showLabel`, `shortcut`, `tooltip`.

`Fluent2ToolbarSize`: `small`, `medium`, `large`

`RawMenuEntry(…)`: An item of a menu: a command, a submenu with `children`, or a line between items.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `Object? data`: Anything else your builder needs to draw it.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? accessKey`: The letter that chooses it at once while its menu is open, such as "N" for New.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.

Has to be true: `accessKey == null || accessKey.length == 1`.

`RawMenuEntry.divider(…)`: A line between items. Without `label`, `onPressed`, `children`, `shortcut`, `checked`, `data`, `isDestructiveAction`, `labelWidget`, `leading`, `accessKey`, `isRadio`.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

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
```

## The commands of an app

Add a note under New, then remove it with the bin. The order of the list is under More, where the commands that people need less always are.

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
```
