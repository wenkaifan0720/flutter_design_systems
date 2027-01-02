# Popover in Windows 95

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/windows_95.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/windows_95.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/windows_95.md) when the app needs an answer before anything else.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read sharing details

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Win95Popover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => Win95Button(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the control, which opens the pane with `anchor.toggle`.
- `content`: Builds what is in the pane.
- `semanticLabel`: The name of the pane for a screen reader.
- `side`: The side of the control where it opens; the other one when there is no room.
- `alignEnd`: Whether it ends where the control ends, instead of beginning with it.
- `width`: How wide it is at most, in pixels.

API: [Win95Popover](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Popover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
