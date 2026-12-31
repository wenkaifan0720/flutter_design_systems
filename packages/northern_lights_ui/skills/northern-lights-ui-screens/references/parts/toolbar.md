# Toolbar: `AuroraToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`AuroraButtonGroup`](button-group.md) for two to four buttons.
- [`AuroraMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`AuroraAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`AuroraToolbar(…)`

- `required List<Widget> children`: The tools.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether it is horizontal or vertical.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the menu for the tools that don't fit, from their numbers in `children`.
- `bool framed = true`: Whether it has a background.

## Its pieces

`AuroraToolbarDivider(…)`: A line between two groups of an `AuroraToolbar`.

- `Axis direction = Axis.horizontal`: The direction of the toolbar.

Used with it: [`AuroraButton`](button.md), [`AuroraIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraToolbar(
        semanticLabel: 'Text formatting',
        children: [
          AuroraIconButton.plain(
            icon: const Text('B', semanticsLabel: ''),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          AuroraIconButton.plain(
            icon: const Text('I', semanticsLabel: ''),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          AuroraIconButton.plain(
            icon: const Text(
              'U',
              semanticsLabel: '',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const AuroraToolbarDivider(),
          AuroraButton.text(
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
