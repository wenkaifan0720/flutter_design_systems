# One-time code in Cyberpunk

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/cyberdeck.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md) for a code whose length can differ.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `length`: How many digits the code has.
- `controller`: Reads and sets the code from outside.
- `focusNode`: The focus node; null creates one.
- `onChanged`: Called when the code changes.
- `onCompleted`: Called when all digits are there.
- `enabled`: Whether it can be used.
- `isError`: Whether the code is wrong.
- `obscureText`: Whether the digits are hidden.
- `semanticLabel`: The name for a screen reader; null takes `RawWidgetsLocalizations.oneTimeCodeLabel`, in the app's language.
- `style`: Its style, over `CyberdeckThemeData.otpFieldStyle` and `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckOtpField](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
