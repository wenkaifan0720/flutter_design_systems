# Toolbar in Ledger

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ledger.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/ledger.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/ledger.md) for the title and the actions of a page.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Format a note

Bold, Italic and Underline are icon buttons that stay on with `selected`.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          LedgerIconButton(
            const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          LedgerIconButton(
            const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          LedgerIconButton(
            const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          LedgerButton.text(
            const Text('Clear formatting'),
            size: LedgerButtonSize.small,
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
  const LedgerApp(
    currency: 'USD',
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader.
- `children`: The controls, such as `LedgerIconButton`s.
- `direction`: Whether they are side by side or below each other.
- `overflowBuilder`: Builds a button for the controls that don't fit, by their indexes in `children`; null makes the row scroll.

API: [LedgerToolbar](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
