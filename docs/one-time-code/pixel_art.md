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

- `semanticLabel`: Its name for a screen reader when there is no labelText.
- `length`: How many figures the code has, a well each.
- `onChanged`: Called as the code changes.
- `onCompleted`: Called once every well holds a figure.
- `obscureText`: Whether the figures show as blocks.

API: [PixelOtpField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
