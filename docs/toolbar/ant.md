# Toolbar in Ant Design

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ant.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/ant.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/ant.md) for the title and the actions of a page.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Format a note

It is one stop for Tab; the arrow keys move from tool to tool.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          AntButton.icon(
            type: bold ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.boldOutlined),
            semanticLabel: 'Bold',
            onPressed: () => setState(() => bold = !bold),
          ),
          AntButton.icon(
            type: italic ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.italicOutlined),
            semanticLabel: 'Italic',
            onPressed: () => setState(() => italic = !italic),
          ),
          AntButton.icon(
            type: underline ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.underlineOutlined),
            semanticLabel: 'Underline',
            onPressed: () => setState(() => underline = !underline),
          ),
          const AntToolbarDivider(),
          AntButton(
            type: AntButtonType.text,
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
  const AntApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The buttons and other controls, in order.
- `semanticLabel`: The name for a screen reader.
- `direction`: Whether the buttons are in a row or in a column.
- `overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`.
- `framed`: Whether it has a background and a border.

API: [AntToolbar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
