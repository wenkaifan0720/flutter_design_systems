# One-time code in Civic

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/civic.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/civic.md) for a code whose length can differ.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Enter a code

```dart
import 'package:civic_ui/civic_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});
  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => CivicCodeField(
    length: 4,
    labelText: 'Verification code',
    helperText: digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
    onChanged: (code) => setState(() => digits = code.length),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters the code has.
- `labelText`: Asks for the code.
- `helperText`: Says where the code was sent.
- `onChanged`: Receives the code as it is typed.
- `onCompleted`: Receives the code once every place is filled.
- `errorText`: Says what is wrong with the code.

API: [CivicCodeField](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicCodeField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
