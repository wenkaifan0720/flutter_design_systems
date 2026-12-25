# Toolbar: `FrostedButtonGroup`

A toolbar groups the commands that act on one thing, such as an editor's formatting, into a single strip that takes one Tab stop. Use it for a set of related, frequently used commands; use a menu bar for an application's full command set.

## How it is made

`FrostedButtonGroup(…)`

- `required List<FrostedButtonGroupItem> items`: Bold, Italic and Underline glyph acts that stand on the tint while `selected` (`showLabel: false` keeps their names spoken), and Clear formatting.
- `String? semanticLabel`: Names the toolbar for assistive technology.

## Its pieces

`FrostedButtonGroupItem(…)`

- `required Widget label`: The act's words.
- `Widget? icon`: Its glyph, before the text.
- `VoidCallback? onPressed`: What a press does; null makes this act inert.
- `bool? selected`: Whether it stands chosen; null for a plain act.
- `bool showLabel = true`: Whether the text is printed (an icon-only act keeps them spoken).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:frosted_ui/frosted_ui.dart';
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
      FrostedButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          FrostedButtonGroupItem(
            label: const Text('Bold'),
            icon: const Icon(LucideIcons.bold),
            showLabel: false,
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          FrostedButtonGroupItem(
            label: const Text('Italic'),
            icon: const Icon(LucideIcons.italic),
            showLabel: false,
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          FrostedButtonGroupItem(
            label: const Text('Underline'),
            icon: const Icon(LucideIcons.underline),
            showLabel: false,
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          FrostedButtonGroupItem(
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
