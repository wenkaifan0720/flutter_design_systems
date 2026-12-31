# One-time code: `CivicCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`CivicPasswordField`](password-field.md) for a secret people keep.
- [`CivicTextField`](text-field.md) for a code whose length can differ.

## How it is made

`CivicCodeField(…)`

- `int length = 6`: The number of characters.
- `RawOtpController? controller`: The controller of the code; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `ValueChanged<String>? onChanged`: Called with the code while it changes.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `ValueChanged<String>? onSubmitted`: Called with the code when the user presses the button for done on the keyboard.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the characters are hidden, as for a PIN.
- `TextInputType keyboardType = TextInputType.number`: The kind of keyboard; numbers unless you set it.
- `List<TextInputFormatter> inputFormatters = const []`: Formats what is typed, such as to make letters large.

Has to be true: `length > 0`.

## Its pieces

`RawOtpController(…)`: Holds the code of a `RawOtpField`.

- `required int length`: The number of characters.
- `String initialValue = ''`: The value at first.
- `RegExp? allowed`: Which characters it takes; digits by default.
- `TextEditingController? text`: The text controller behind the boxes.

Has to be true: `length > 0`.

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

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
```
