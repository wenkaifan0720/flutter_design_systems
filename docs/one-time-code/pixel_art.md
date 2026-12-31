# One-time code in Pixel

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/pixel_art.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md) for a code whose length can differ.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Enter a code

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const PixelGapY(6),
        PixelText(
          digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader, when there is no `labelText`; "One-time code" in the app's language when null.
- `length`: How many digits the code has.
- `onChanged`: Called with the digits typed so far.
- `onCompleted`: Called with the code when it is complete.
- `obscureText`: Whether the digits are hidden.

API: [PixelOtpField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
