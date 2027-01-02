# Checkbox

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for several choices under one question.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cupertino.md).

## Request a receipt

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntCheckbox(
          label: const Text('Email receipt'),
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
  const AntApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is checked; null is partly checked, with `tristate`.
- `onChanged`: Called with the new value; null disables it.
- `label`: The label.
- `semanticLabel`: The name for a screen reader; the label when null.
- `tristate`: Whether it can be partly checked too, with the value null.
- `isError`: Whether it has an error, which makes it red.

API: [AntCheckbox](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its label and whether it is checked.
- **Direction and type.** The box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
