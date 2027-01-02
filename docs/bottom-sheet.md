# Bottom sheet

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cupertino.md).

## Read a delivery note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntPopup<void>(
      context: context,
      semanticLabel: 'Delivery note',
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 48, 32),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `semanticLabel`: The name of the sheet for a screen reader.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `showCloseButton`: Whether the sheet has a close button.

API: [showAntPopup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntPopup.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
