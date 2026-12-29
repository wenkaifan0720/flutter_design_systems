# Button in HyperOS

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hyper.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hyper.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hyper.md) for an action that comes in a few variants.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Save a draft

`HyperButton.primary` is for the main action and has the accent. `HyperButton.text` has no background until you point at it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      HyperButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed. Null disables it.
- `child`: The label, usually a `Text`.
- `icon`: An icon before the label, usually a `HyperIcon`.
- `onLongPress`: Called when the button is held down.
- `isDestructiveAction`: Whether the action deletes or ends something. The label turns red.
- `loading`: Whether the action is still running. A ring turns in the button, and presses are ignored.
- `style`: The feel for this button: with `const HyperFeel(corners: 0.4).asStyle()` its corners are tighter, with `press: 2` it gets twice as dark under a finger.

API: [HyperButton](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
