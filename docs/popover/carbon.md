# Popover in IBM Carbon

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/carbon.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/carbon.md) when the app needs an answer before anything else.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read sharing details

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        CarbonButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: The key that opens it: given the toggle and whether it is open.
- `content`: What it holds, given a way to close it.
- `side`: Which side of the key it floats on.
- `width`: Its width; null: the style's `RawStyle.fixedSize` width, else as wide as what it holds, up to Carbon's 368.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `CarbonThemeData.popoverStyle`: the sheet's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its padding (`RawStyle.padding`), its size, the text in it (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the spring it opens on (`RawStyle.motion`).

API: [CarbonPopover](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
