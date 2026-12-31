# Toolbar: `PixelToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`PixelButtonGroup`](button-group.md) for two to four buttons.
- [`PixelMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`PixelAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`PixelToolbar(…)`

- `required List<Widget> children`: The buttons.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a menu for the buttons that don't fit, given their indexes in `children`.
- `bool framed = true`: Whether it has a background and an outline.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          PixelIconButton(
            icon: const Text(
              'B',
              semanticsLabel: '',
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          PixelIconButton(
            icon: const Text(
              'I',
              semanticsLabel: '',
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          PixelIconButton(
            icon: const Text(
              'U',
              semanticsLabel: '',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          PixelButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const PixelGapY(8),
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
