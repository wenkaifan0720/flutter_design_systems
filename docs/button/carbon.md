# Button in IBM Carbon

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/carbon.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/carbon.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/carbon.md) for an action that comes in a few variants.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Save a draft

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      CarbonButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called on a press; null turns the button off.
- `child`: Its text.
- `icon`: An icon 16 from its end (16 px; `CarbonIcon` draws Carbon's 16 px drawing). On a ghost button it follows the label, 8 after it.
- `isDestructiveAction`: Whether it confirms a loss: Carbon's danger kind.
- `small`: Carbon's `sm` button (32 high, a 40 target) for a row, a toolbar or a tile's foot.
- `expand`: Whether it takes the width it is given, as a button in a fluid button set.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: Its name for a screen reader, when its text is not.
- `style`: Overrides, over the theme's style for its kind (`CarbonThemeData.buttonStyle` for secondary and tertiary, `CarbonThemeData.primaryButtonStyle`, `CarbonThemeData.textButtonStyle` for ghost), for its state: its fill (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, an overlay (`RawStyle.overlayColor`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and icon (`RawStyle.iconColor`, `RawStyle.iconSize`), its padding (`RawStyle.padding`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`), where its content sits (`RawStyle.alignment`), its target (`RawStyle.tapTargetSize`, never under a finger's), its pointer (`RawStyle.mouseCursor`), its motion (`RawStyle.motion`) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
