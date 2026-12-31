# Toolbar: `PolariscopeToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`PolariscopeButtonGroup`](button-group.md) for two to four buttons.
- [`PolariscopeMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`PolariscopeAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`PolariscopeToolbar(…)`

- `required List<Widget> children`: The buttons and other controls, in order, with a `PolariscopeToolbarDivider` between groups.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether it is a row or a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`; null lets the toolbar scroll.
- `bool framed = true`: Whether it has a background.

## Its pieces

`PolariscopeToolbarDivider(…)`: A line between the groups of a `PolariscopeToolbar`.

- `Axis direction = Axis.horizontal`: The toolbar's direction.

Used with it: [`PolariscopeButton`](button.md), [`PolariscopeIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeToolbar(
        semanticLabel: 'Text formatting',
        children: [
          PolariscopeIconButton(
            icon: const Text('B', semanticsLabel: ''),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          PolariscopeIconButton(
            icon: const Text('I', semanticsLabel: ''),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          PolariscopeIconButton(
            icon: const Text(
              'U',
              semanticsLabel: '',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const PolariscopeToolbarDivider(),
          PolariscopeButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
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
