# Popover in Liquid Glass

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/liquid_glass.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) when the app needs an answer before anything else.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read sharing details

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadSharingDetails extends StatefulWidget {
  const ReadSharingDetails({super.key});

  @override
  State<ReadSharingDetails> createState() => _ReadSharingDetailsState();
}

class _ReadSharingDetailsState extends State<ReadSharingDetails> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Sharing details',
    content: (_) => const Padding(
      padding: EdgeInsets.all(20),
      child: Text('Only invited people can read this file.'),
    ),
    child: GlassButton(
      onPressed: () => setState(() => open = true),
      expanded: open,
      child: const Text('Sharing details'),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `open`: Whether it is there.
- `onOpenChanged`: Asks to close it, after a tap beside it, Escape or the system's back.
- `content`: What lies on it.
- `child`: What it points at.
- `place`: Where it goes, when its caller decides that rather than the popover: given the box of `child`, the size of the glass and the room there is inside `margin`, all in one space, it says where the glass's top left corner goes and where it grows from.
- `kind`: Regular or clear.
- `shape`: The outline of the glass without its tail.
- `semanticLabel`: What a screen reader calls it.
- `greysTint`: Whether the tint of what lies under it is grey while it is there, as iOS greys it under a popover; what lies on it keeps its colour.

API: [GlassPopover](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
