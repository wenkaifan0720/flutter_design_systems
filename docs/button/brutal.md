# Button in Brutalism

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/brutal.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/brutal.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/brutal.md) for an action that comes in a few variants.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Save a draft

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      BrutalButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Runs the action. Pass null to disable it.
- `isDestructiveAction`: Uses the destructive treatment for an irreversible action.
- `style`: Overrides the themed button style.
- `icon`: Adds an icon to the component.
- `focusNode`: Supplies the FocusNode owned by the caller.
- `autofocus`: Requests keyboard focus when the control first appears.
- `onLongPress`: Runs an alternate action on a held press.
- `busy`: Suppresses activation while the action is in progress.

API: [BrutalButton](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
