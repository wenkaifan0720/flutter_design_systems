# Toolbar in Civic

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/civic.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/civic.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/civic.md) for the title and the actions of a page.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Format a note

```dart
import 'package:civic_ui/civic_ui.dart';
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
      CivicToolbar(
        semanticLabel: 'Text formatting',
        children: [
          CivicIconButton(
            icon: const Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          CivicIconButton(
            icon: const Icon(LucideIcons.italic),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          CivicIconButton(
            icon: const Icon(LucideIcons.underline),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          CivicButton.secondary(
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
  const CivicApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `direction`: Along a row, or down a column.

API: [CivicToolbar](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
