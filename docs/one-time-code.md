# One-time code

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for a code whose length can differ.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cupertino.md).

## Enter a code

```dart
import 'package:appliance_ui/appliance_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});

  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const SizedBox(height: 12),
        Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the single code entry.
- `length`: Number of digits expected.
- `onChanged`: Receives the whole value after each edit.

API: [ApplianceOtpField](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
