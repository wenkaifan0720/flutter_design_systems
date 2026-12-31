# Toolbar: `AntToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`AntCompact`](button-group.md) for two to four buttons.
- [`AntMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`AntNavBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`AntToolbar(…)`

- `required List<Widget> children`: The buttons and other controls, in order.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`.
- `bool framed = true`: Whether it has a background and a border.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

`AntIconData(path, …)`

- `String path`: The SVG path data.
- `Rect box = innerBox`: The part of the drawing that fills the icon's square.
- `bool evenOdd = false`: Whether a shape inside another cuts a hole in it whichever way it runs.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`AntToolbarDivider(…)`

- `Axis direction = Axis.horizontal`: The direction of the toolbar, not that of the line.

Used with it: [`AntButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  // A screen reader says "selected" for a letter that is on.
  Widget _letter(
    AntIconData icon,
    String name, {
    required bool on,
    required VoidCallback onPressed,
  }) => MergeSemantics(
    child: Semantics(
      selected: on,
      child: AntButton.icon(
        type: on ? AntButtonType.primary : AntButtonType.text,
        icon: AntIcon(icon),
        semanticLabel: name,
        onPressed: onPressed,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          _letter(
            AntIcons.boldOutlined,
            'Bold',
            on: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          _letter(
            AntIcons.italicOutlined,
            'Italic',
            on: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          _letter(
            AntIcons.underlineOutlined,
            'Underline',
            on: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const AntToolbarDivider(),
          AntButton(
            type: AntButtonType.text,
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
