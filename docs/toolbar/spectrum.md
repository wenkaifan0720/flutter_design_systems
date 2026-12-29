# Toolbar in Adobe Spectrum

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/spectrum.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/spectrum.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/spectrum.md) for the title and the actions of a page.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Format a note

Each toggle is a `SpectrumToggleButton.icon`.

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

void main() => runApp(
  const SpectrumApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The buttons, in reading order.
- `semanticLabel`: The name of the toolbar, for a screen reader.
- `direction`: Whether the buttons are in a row or in a column.
- `overflowBuilder`: Builds a More button for the buttons that do not fit. Without it the row scrolls.
- `framed`: Whether the toolbar has a background and an outline.

API: [SpectrumToolbar](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
