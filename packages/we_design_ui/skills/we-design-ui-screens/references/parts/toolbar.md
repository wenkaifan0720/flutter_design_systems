# Toolbar: `WeToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`WeButtonGroup`](button-group.md) for two to four buttons.
- [`WeMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`WeAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`WeToolbar(…)`

- `required List<Widget> children`: The buttons and other controls, in order.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`.
- `bool framed = false`: Whether it has a background.

## Its pieces

`WeToolbarDivider(…)`: A line between two groups of buttons in a `WeToolbar`.

- `Axis direction = Axis.horizontal`: The direction of the toolbar, not that of the line.

Used with it: [`WeButton`](button.md), [`WeIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeToolbar(
        semanticLabel: 'Text formatting',
        children: [
          WeIconButton(
            icon: const Text('B', semanticsLabel: ''),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          WeIconButton(
            icon: const Text('I', semanticsLabel: ''),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          WeIconButton(
            icon: const Text(
              'U',
              semanticsLabel: '',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const WeToolbarDivider(),
          WeButton.text(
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
