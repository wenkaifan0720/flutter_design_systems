# One-time code in Art Deco

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/lacquer.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md) for a code whose length can differ.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Enter a code

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerOtpField(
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
  const LacquerApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters.
- `controller`: The code, for a caller that reads or sets it.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `onChanged`: Called as the code changes.
- `onCompleted`: Called with the whole code once every box is filled.
- `enabled`: Whether it takes input.
- `error`: Marks the entered code as invalid.
- `obscureText`: Whether the characters are hidden.
- `autofocus`: Requests focus when the control first appears.
- `semanticLabel`: Its name to a screen reader; null: "One-time code".
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`: `backgroundColor` the wells, `textStyle` the characters.

API: [LacquerOtpField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
