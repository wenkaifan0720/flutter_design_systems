# Popover in Mac OS 9

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/mac_os_9.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/mac_os_9.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/mac_os_9.md) when the app needs an answer before anything else.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read sharing details

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Popover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => MacOs9Button(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the control, which opens the pane with `anchor.toggle`.
- `content`: Builds what stands in the pane.
- `semanticLabel`: The name of the pane, for screen readers.
- `side`: The side of the control where it opens.
- `alignEnd`: Whether it ends where the control ends, instead of beginning with it.
- `width`: How wide it is at most, in pixels of the design.

API: [MacOs9Popover](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Popover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
