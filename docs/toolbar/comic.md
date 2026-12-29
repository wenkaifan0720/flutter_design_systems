# Toolbar in Comic

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/comic.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/comic.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/comic.md) for the title and the actions of a page.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Format a note

Comic's toolbar is its button group: actions in one inked trough.

```dart
import 'package:comic_ui/comic_ui.dart';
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
      ComicButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          ComicButtonGroupItem(
            'Bold',
            icon: const Icon(LucideIcons.bold),
            iconOnly: true,
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ComicButtonGroupItem(
            'Italic',
            icon: const Icon(LucideIcons.italic),
            iconOnly: true,
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ComicButtonGroupItem(
            'Underline',
            icon: const Icon(LucideIcons.underline),
            iconOnly: true,
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ComicButtonGroupItem(
            'Clear formatting',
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

void main() => runApp(
  const ComicApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `items`: Bold, Italic and Underline actions that take the chosen fill while `selected`, and Clear formatting.

API: [ComicButtonGroup](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
