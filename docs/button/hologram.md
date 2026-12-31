# Button in Hologram

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hologram.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hologram.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hologram.md) for an action that comes in a few variants.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Save a draft

`HologramButton.primary` is the dense projection for a screen's main action; `HologramButton.text` is words of light with no plane.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      HologramButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called on a tap or Enter; null disables the button.
- `child`: The label.
- `icon`: An icon before the label.
- `isDestructiveAction`: Whether the action destroys something.
- `onLongPress`: Called on a long press.
- `semanticLabel`: What a screen reader says instead of the label.
- `style`: Its style, over `HologramThemeData.buttonStyle`, `HologramThemeData.primaryButtonStyle` or `HologramThemeData.textButtonStyle`.

API: [HologramButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
