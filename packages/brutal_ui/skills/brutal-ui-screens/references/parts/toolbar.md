# Toolbar: `BrutalButtonGroup`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`BrutalMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`BrutalAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

With the constructors and parameters on the page [Button group](button-group.md): it is the same component.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      BrutalButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          BrutalButtonGroupItem(
            icon: const Icon(LucideIcons.bold),
            tooltip: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          BrutalButtonGroupItem(
            icon: const Icon(LucideIcons.italic),
            tooltip: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          BrutalButtonGroupItem(
            icon: const Icon(LucideIcons.underline),
            tooltip: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          BrutalButtonGroupItem(
            label: const Text('Clear formatting'),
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
