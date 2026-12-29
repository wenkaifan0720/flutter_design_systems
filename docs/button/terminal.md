# Button in Terminal

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/terminal.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/terminal.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/terminal.md) for an action that comes in a few variants.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Save a draft

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      TermButton.filled(
        label: Text(saved ? 'Draft saved' : 'Save draft'),
        onPressed: saved ? null : () => setState(() => saved = true),
      ),
      TermButton(
        label: Text('Reset'),
        onPressed: saved ? () => setState(() => saved = false) : null,
      ),
    ],
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `label`: Text shown on the action.
- `onPressed`: Runs the action. Pass null to disable it.
- `shortcut`: Prints the keyboard hint beside the label.
- `isDestructiveAction`: Uses the destructive colour.
- `style`: Overrides the key’s fill, colour or border.

API: [TermButton](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
