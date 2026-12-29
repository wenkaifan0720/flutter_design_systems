# Popover in HyperOS

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hyper.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hyper.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hyper.md) when the app needs an answer before anything else.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read sharing details

Over a picture a popover is glass. Press Escape or tap outside it to close it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: HyperPopover(
        semanticLabel: 'Sharing details',
        builder: (_, anchor) => HyperButton(
          onPressed: anchor.toggle,
          child: const Text('Sharing details'),
        ),
        content: (_, close) =>
            const Text('Only invited people can read this file.'),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `content`: Builds the content. It is given a function that closes the popover.
- `semanticLabel`: The name of the popover, for a screen reader.
- `width`: The width of the popover.
- `style`: The feel for this popover: with `const HyperFeel(glass: HyperGlass.off).asStyle()` it is solid.

API: [HyperPopover](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
