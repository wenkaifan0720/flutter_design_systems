# One-time code: `MacOs9OtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`MacOs9PasswordField`](password-field.md) for a secret people keep.
- [`MacOs9TextField`](text-field.md) for a code whose length can differ.

## How it is made

`MacOs9OtpField(…)`

- `int length = 6`: How many characters the code has.
- `RawOtpController? controller`: The code; null lets the field keep it.
- `FocusNode? focusNode`: The focus node of the field.
- `ValueChanged<String>? onChanged`: Called with the code after each change.
- `ValueChanged<String>? onCompleted`: Called with the code when its last character is there.
- `String? labelText`: The label above the boxes.
- `String? helperText`: What helps to fill in the code, in small letters under the boxes.
- `String? errorText`: What is wrong with the code, in red under the boxes.
- `String? semanticLabel`: The name for screen readers, if there is no `labelText`.
- `bool obscureText = false`: Whether dots stand for the characters.
- `bool enabled = true`: Whether the field can be used.
- `bool autofocus = false`: Whether the field takes the focus when it appears.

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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9OtpField(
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
```
