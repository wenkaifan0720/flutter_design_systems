# One-time code

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for a code whose length can differ.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cupertino.md).

## Enter a code

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntOtp(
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
  const AntApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: The number of characters.
- `controller`: The controller of the code; null creates one.
- `onChanged`: Called with the code so far when it changes.
- `onCompleted`: Called with the code when it is complete.
- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `obscureText`: Whether the characters are shown as dots.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [AntOtp](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntOtp-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
