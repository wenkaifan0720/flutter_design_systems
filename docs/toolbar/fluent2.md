# Toolbar in Fluent 2

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/fluent2.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) for the title and the actions of a page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Format a note

Commands that do not fit fold into the More button at the end of the row, which opens a menu of them.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Toolbar(
        semanticLabel: 'Text formatting',
        items: [
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textBold),
            label: 'Bold',
            checked: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textItalic),
            label: 'Italic',
            checked: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textUnderline),
            label: 'Underline',
            checked: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          const Fluent2ToolbarItem.divider(),
          Fluent2ToolbarItem.button(
            icon: const Fluent2Icon(Fluent2Icons.textClearFormatting),
            label: 'Clear formatting',
            showLabel: true,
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
  const Fluent2App(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `items`: Bold, Italic and Underline toggles, a divider and Clear formatting.
- `size`: Fluent's toolbar size: its space round the commands.
- `vertical`: Stacks the commands in a column.

API: [Fluent2Toolbar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Toolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group named Text formatting; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
