# Button in Neumorphism

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/neumorphism.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/neumorphism.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/neumorphism.md) for an action that comes in a few variants.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Save a draft

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      NeumorphicButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The label, usually a `Text`.
- `onPressed`: Called when it is pressed; null disables it.
- `size`: Its size.
- `wide`: Whether it fills the available width; at the bottom of a page, only on a phone.
- `leading`: A widget before the label, in place of `icon`.
- `busy`: Whether the action is going on.

API: [NeumorphicButton](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
