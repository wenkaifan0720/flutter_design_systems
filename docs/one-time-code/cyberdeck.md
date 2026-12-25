# One-time code in Cyberdeck

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/cyberdeck.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md) for a code whose length can differ.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Enter a code

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckOtpField(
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
  const CyberdeckApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: Number of character cells.
- `controller`: Optional OTP controller.
- `focusNode`: Optional focus node.
- `onChanged`: Called as digits are entered.
- `onCompleted`: Called when all cells are filled.
- `enabled`: Whether input is enabled.
- `isError`: Marks all cells in the error colour.
- `obscureText`: Hides entered characters with bullets.
- `semanticLabel`: Screen-reader label.
- `style`: Overrides, over `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckOtpField](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
