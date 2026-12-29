# Popover in Adobe Spectrum

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/spectrum.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/spectrum.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/spectrum.md) when the app needs an answer before anything else.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read sharing details

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => SpectrumButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `content`: Builds the content. It is given a function that closes the popover.
- `semanticLabel`: The name of the popover, for a screen reader.
- `width`: The width of the popover.

API: [SpectrumPopover](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
