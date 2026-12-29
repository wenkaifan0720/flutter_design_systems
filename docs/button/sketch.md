# Button in Sketch

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/sketch.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/sketch.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/sketch.md) for an action that comes in a few variants.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Save a draft

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      SketchButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called on a press; null turns the key off.
- `child`: Its text.
- `icon`: An icon before its text; the bin by default with `isDestructiveAction`.
- `isDestructiveAction`: Whether it confirms a loss: in the error colour, the bin before its text.
- `small`: A small key (36 high) for a row or a card's foot.
- `expand`: Whether it takes the width it is given.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: Its name for a screen reader, when its text is not.
- `style`: Overrides, over the theme's style for its kind: `RawStyle.backgroundColor` the background inside, `RawStyle.sideColor` the line, `RawStyle.foregroundColor` the text, `RawStyle.padding`, `RawStyle.minimumSize`, `RawStyle.textStyle`, `RawStyle.corners` each corner's step (one per corner).

API: [SketchButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
