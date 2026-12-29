# Popover in Civic

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/civic.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) when the app needs an answer before anything else.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read sharing details

Enter or Space opens it with the focus inside; Escape closes it and the focus goes back to Sharing details.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CivicPopover(
    title: Text('Sharing details'),
    content: const Text('Only invited people can read this file.'),
    builder: (context, anchor) => CivicButton.secondary(
      expand: false,
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds what opens the popover, given its anchor.
- `content`: What the popover says.
- `title`: Names the popover, as its heading.
- `semanticLabel`: Names it for a screen reader where there is no title.
- `side`: Which side of the anchor it opens on.
- `width`: Its width where there is room.

API: [CivicPopover](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
