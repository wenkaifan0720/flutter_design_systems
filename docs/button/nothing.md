# Button in Nothing OS

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/nothing.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/nothing.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/nothing.md) for an action that comes in a few variants.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Save a draft

`NothingButton.primary` is for the main action. `NothingButton.accent` has the accent colour and is for the one thing that matters on a page. `NothingButton.soft` has a quiet fill, for a second wide button in a dialog. `NothingButton.text` has no edge.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      NothingButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed. Null disables it.
- `child`: The label, usually a `Text`.
- `icon`: An icon before the label, usually a `NothingIcon`.
- `onLongPress`: Called when the button is held down.
- `isDestructiveAction`: Whether the action deletes or ends something. The label turns red.
- `loading`: Whether the action is still running. Dots take the label's place, and presses are ignored.
- `expand`: Whether the button fills the width, a little taller, for buttons under each other in a dialog.
- `semanticLabel`: What a screen reader reads instead of the label.

API: [NothingButton](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
