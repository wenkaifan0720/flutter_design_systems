# Popover in Art Deco

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/lacquer.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/lacquer.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/lacquer.md) when the app needs an answer before anything else.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read sharing details

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        LacquerButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: The key that opens it: given the toggle and whether it is open.
- `content`: What it holds, given a way to close it.
- `side`: Which side of the key it floats on.
- `width`: Its width.
- `semanticLabel`: What a screen reader calls it.

API: [LacquerPopover](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
