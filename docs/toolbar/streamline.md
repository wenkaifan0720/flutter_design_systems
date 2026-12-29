# Toolbar in Streamline

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/streamline.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/streamline.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/streamline.md) for the title and the actions of a page.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Format a note

Bold, Italic and Underline are a toggle group: piano keys that latch down while on. Arrows move between the bar's keys.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  static const _styles = [
    ('bold', 'Bold'),
    ('italic', 'Italic'),
    ('underline', 'Underline'),
  ];

  Set<String> styles = {};

  void toggle(String style) => setState(
    () => styles = styles.contains(style)
        ? ({...styles}..remove(style))
        : {...styles, style},
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      StreamlineToolbar(
        semanticLabel: 'Text formatting',
        // Where the keys do not fit (a phone, large text), the last fold
        // into a More key's menu.
        overflowBuilder: (context, hidden) => StreamlineMenu(
          semanticLabel: 'More formatting',
          entries: [
            if (hidden.contains(0))
              for (final (style, label) in _styles)
                StreamlineMenuEntry(
                  label: label,
                  icon: styles.contains(style)
                      ? const StreamlineIcon(StreamlineIcons.success)
                      : null,
                  onPressed: () => toggle(style),
                ),
            if (hidden.contains(2))
              StreamlineMenuEntry(
                label: 'Clear formatting',
                onPressed: styles.isEmpty ? null : () => setState(styles.clear),
              ),
          ],
          builder: (context, anchor) => StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.more),
            semanticLabel: 'More formatting',
            flat: true,
            onPressed: anchor.toggle,
          ),
        ),
        children: [
          StreamlineToggleGroup<String>(
            semanticLabel: 'Style',
            options: [
              for (final (style, label) in _styles)
                StreamlineToggleOption(value: style, label: label),
            ],
            selected: styles,
            onSelectionChanged: (next) => setState(() => styles = next),
          ),
          const StreamlineToolbarDivider(),
          StreamlineButton(
            small: true,
            onPressed: styles.isEmpty ? null : () => setState(styles.clear),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: styles.contains('bold') ? FontWeight.w700 : null,
          fontStyle: styles.contains('italic') ? FontStyle.italic : null,
          decoration: styles.contains('underline')
              ? TextDecoration.underline
              : null,
        ),
      ),
    ],
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The bar's keys and groups, in reading order.
- `semanticLabel`: Names the toolbar for assistive technology.
- `direction`: Along a row, or down a column.
- `overflowBuilder`: Builds a more key for the keys that do not fit; null: the row scrolls instead.
- `framed`: Whether the keys sit on an enamel plate.

API: [StreamlineToolbar](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
