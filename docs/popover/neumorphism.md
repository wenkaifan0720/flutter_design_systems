# Popover in Neumorphism

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/neumorphism.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/neumorphism.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/neumorphism.md) when the app needs an answer before anything else.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read sharing details

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicPopover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        NeumorphicButton(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `trigger`: Builds the control that opens the popover.
- `content`: Supplies the note inside the open panel.
- `semanticLabel`: Names the panel for assistive technology.
- `width`: Sets the preferred width of the open panel.
- `align`: Aligns the panel with its anchor.

API: [NeumorphicPopover](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
