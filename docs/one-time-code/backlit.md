# One-time code in Backlit

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/backlit.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/backlit.md) for a code whose length can differ.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Enter a code

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitOtpField(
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
  const BacklitApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters the code has.
- `controller`: The code, when the caller holds it.
- `focusNode`: Its focus.
- `onChanged`: Called with the code as it changes.
- `onCompleted`: Called with the code once every cell holds a character.
- `labelText`: The words over it.
- `helperText`: Help under it.
- `errorText`: An error under it.
- `obscureText`: Whether the characters are hidden.
- `enabled`: Whether it takes a code.
- `autofocus`: Whether it takes focus when it appears.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.

API: [BacklitOtpField](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
