# One-time code in Hologram

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/hologram.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hologram.md) for a code whose length can differ.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Enter a code

One field under the cells: typing fills them in turn, Backspace steps back, and a pasted code fills them all.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramOtpField(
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
  const HologramApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: The number of digits.
- `onChanged`: Called when the code changes.
- `onCompleted`: Called with the code when all boxes are filled.
- `semanticLabel`: The name for a screen reader.
- `obscureText`: Whether dots are shown instead of the digits.
- `style`: Its style, over `HologramThemeData.otpFieldStyle` and then `HologramThemeData.textFieldStyle`.

API: [HologramOtpField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
