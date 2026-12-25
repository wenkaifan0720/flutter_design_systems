# One-time code in Liquid Glass

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/liquid_glass.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for a code whose length can differ.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Enter a code

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          verified: digits == 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const SizedBox(height: 12),
        Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many boxes, when there is no `controller`.
- `controller`: Holds the code, when the app does; it disposes it.
- `onChanged`: Called with the code as it changes.
- `onCompleted`: Called once each time every box is filled.
- `verified`: Whether the code was found right: a tick shows beside the boxes.
- `error`: Why the code was wrong; the boxes empty when it is given, and it shows below them until a character is typed.
- `obscureText`: Whether the characters are hidden (a PIN).
- `semanticLabel`: What a screen reader calls it; null: "one-time code" in the app's language.

API: [GlassOtpField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
