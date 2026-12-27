# Popover in Claymorphism

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/clay.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/clay.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/clay.md) when the app needs an answer before anything else.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Read sharing details

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ClayPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        ClayButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: The key that opens it: given the toggle and whether it is open.
- `content`: What it holds, given a way to close it.
- `semanticLabel`: What a screen reader calls it.
- `width`: Its width.
- `side`: Which side of the key it floats on.

API: [ClayPopover](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
