# Checkbox

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for several choices under one question.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cupertino.md).

## Request a receipt

```dart
import 'package:appliance_ui/appliance_ui.dart';

class RequestReceipt extends StatefulWidget {
  const RequestReceipt({super.key});

  @override
  State<RequestReceipt> createState() => _RequestReceiptState();
}

class _RequestReceiptState extends State<RequestReceipt> {
  bool receipt = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceCheckbox(
          semanticLabel: 'Email receipt',
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
        ),
        const SizedBox(height: 12),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the choice.
- `value`: Whether a receipt is requested.
- `onChanged`: Updates the request when the checkbox changes.

API: [ApplianceCheckbox](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
