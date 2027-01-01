# Toolbar: `GlassToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`GlassButtonGroup`](button-group.md) for two to four buttons.
- [`GlassMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`GlassNavigationBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`GlassToolbar(…)`

- `required List<Widget> children`: The groups of buttons, texts and spacers, in reading order.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`GlassBarItem`](bars.md), [`GlassBarSpacer`](bars.md), [`GlassButtonGroup`](button-group.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    children: [
      GlassToolbar(
        semanticLabel: 'Text formatting',
        children: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text(
                  'B',
                  semanticsLabel: '',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                semanticLabel: 'Bold',
                selected: bold,
                onPressed: () => setState(() => bold = !bold),
              ),
              GlassBarItem(
                label: const Text(
                  'I',
                  semanticsLabel: '',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                semanticLabel: 'Italic',
                selected: italic,
                onPressed: () => setState(() => italic = !italic),
              ),
              GlassBarItem(
                label: const Text(
                  'U',
                  semanticsLabel: '',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: 'Underline',
                selected: underline,
                onPressed: () => setState(() => underline = !underline),
              ),
            ],
          ),
          const GlassBarSpacer(),
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Clear'),
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
              ),
            ],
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
