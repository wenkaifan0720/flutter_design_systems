# Bottom sheet

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cupertino.md).

## Read a delivery note

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton(
    child: Text('Delivery note'),
    onPressed: () => showApplianceBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `title`: Heading at the top of the panel.
- `builder`: Builds the content inside the sheet.
- `barrierDismissible`: Allows a press outside the sheet to dismiss it.

API: [showApplianceBottomSheet](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/showApplianceBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Delivery note and press Enter. Try Escape, then reopen the sheet and use its close action.
- **Screen readers.** Read from the sheet heading through the note and the dismiss action.
- **Direction and type.** Try larger type on the phone. On wider screens some looks present the same details on a centred surface.
