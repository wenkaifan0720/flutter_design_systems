# Toolbar: `SpectrumToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`SpectrumActionButtonGroup`](button-group.md) for two to four buttons.
- [`SpectrumMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`SpectrumAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`SpectrumToolbar(…)`

- `required List<Widget> children`: The buttons and other controls, in order.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`.
- `bool framed = true`: Whether it has a background and a border.

## Its pieces

`SpectrumToolbarDivider(…)`: A line between two groups of buttons in a `SpectrumToolbar`.

- `Axis direction = Axis.horizontal`: The direction of the toolbar, not that of the line.

Used with it: [`SpectrumActionButton`](tools-and-work.md), [`SpectrumIcon`](page.md), [`SpectrumToggleButton`](tools-and-work.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumToolbar(
        semanticLabel: 'Text formatting',
        children: [
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textBold),
            semanticLabel: 'Bold',
            quiet: true,
            isSelected: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textItalic),
            semanticLabel: 'Italic',
            quiet: true,
            isSelected: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textUnderline),
            semanticLabel: 'Underline',
            quiet: true,
            isSelected: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          const SpectrumToolbarDivider(),
          SpectrumActionButton(
            quiet: true,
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
