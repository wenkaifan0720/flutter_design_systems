# One-time code in Windows 95

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/windows_95.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/windows_95.md) for a code whose length can differ.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Enter a code

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95OtpField(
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
  const Win95App(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters the code has.
- `controller`: The code; null lets the field keep it.
- `onChanged`: Called with the code after each change.
- `onCompleted`: Called with the code when its last character is there.
- `labelText`: The label above the boxes.
- `helperText`: What helps to fill in the code, in small letters under the boxes.
- `errorText`: What is wrong with the code, in red under the boxes.
- `semanticLabel`: The name for screen readers, if there is no `labelText`.
- `obscureText`: Whether dots stand for the characters.
- `enabled`: Whether the field can be used.

API: [Win95OtpField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95OtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
