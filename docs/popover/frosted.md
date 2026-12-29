# Popover in Frosted Glass

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/frosted.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md) when the app needs an answer before anything else.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read sharing details

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedPopover(
    semanticLabel: 'Sharing details',
    builder: (_, controller, child) => FrostedButton.glass(
      child: Text('Sharing details'),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
    content: const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the trigger with the overlay controller.
- `content`: The note displayed in the popover.
- `semanticLabel`: Names the panel.

API: [FrostedPopover](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
