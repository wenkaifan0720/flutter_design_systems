# Toolbar in Hologram

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hologram.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hologram.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hologram.md) for the title and the actions of a page.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Format a note

The toolbar is one tab stop: the arrow keys move between its keys, Home and End go to the first and last.

```dart
import 'package:hologram_ui/hologram_ui.dart';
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

  void clear() => setState(() => bold = italic = underline = false);

  @override
  Widget build(BuildContext context) {
    // Each key, once as a key and once as a menu row for when it no longer
    // fits on the line.
    final toggles = [
      (LucideIcons.bold, 'Bold', bold, () => setState(() => bold = !bold)),
      (
        LucideIcons.italic,
        'Italic',
        italic,
        () => setState(() => italic = !italic),
      ),
      (
        LucideIcons.underline,
        'Underline',
        underline,
        () => setState(() => underline = !underline),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HologramToolbar(
          semanticLabel: 'Text formatting',
          // What does not fit folds into a More menu at the end.
          overflowBuilder: (context, hidden) => HologramMenu(
            semanticLabel: 'More formatting',
            entries: [
              for (final i in hidden)
                if (i < toggles.length)
                  RawMenuEntry(
                    label: toggles[i].$2,
                    checked: toggles[i].$3,
                    onPressed: toggles[i].$4,
                  )
                else if (i == toggles.length + 1)
                  RawMenuEntry(label: 'Clear formatting', onPressed: clear),
            ],
            builder: (context, anchor) => HologramIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: 'More formatting',
              onPressed: anchor.toggle,
            ),
          ),
          children: [
            for (final (icon, label, on, toggle) in toggles)
              HologramIconButton(
                icon: Icon(icon),
                semanticLabel: label,
                selected: on,
                onPressed: toggle,
              ),
            const HologramToolbarDivider(),
            HologramButton.text(
              onPressed: clear,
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
}

void main() => runApp(
  const HologramApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The keys, with `HologramToolbarDivider`s between their groups.
- `semanticLabel`: What a screen reader calls the toolbar.
- `overflowBuilder`: Builds the key that holds the keys that don't fit.
- `direction`: Whether it runs across or down.
- `framed`: Whether it stands in a frame; false inside a bar of its own.
- `style`: Overrides, over `HologramThemeData.toolbarStyle`.

API: [HologramToolbar](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
