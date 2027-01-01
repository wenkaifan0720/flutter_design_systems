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

`Fluent2ToolbarItem.button(…)`: A button, a toggle or a divider in a `Fluent2Toolbar` or a `Fluent2ToolbarGroup`.

- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required Widget icon`: The icon; null for a divider.
- `required String label`: The label, shown with `showLabel`, and the name for a screen reader.
- `required VoidCallback? onPressed`: Called when a button is pressed; null disables it.
- `bool showLabel = false`: Whether the label is shown after the icon.

`Fluent2ToolbarItem.toggle(…)`: A button that is on or off, with `icon`. Also takes `required bool checked`, `required ValueChanged<bool>? onChanged`, `Widget? checkedIcon`. Without `onPressed`.

`Fluent2ToolbarItem.divider(…)`: A line between two groups of buttons. Without `icon`, `label`, `onPressed`, `showLabel`.

`Fluent2ToolbarSize`: `small`, `medium`, `large`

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
