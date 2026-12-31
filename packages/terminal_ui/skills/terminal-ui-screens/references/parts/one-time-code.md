# One-time code: `TermOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`TermPasswordField`](password-field.md) for a secret people keep.
- [`TermTextField`](text-field.md) for a code whose length can differ.

## How it is made

`TermOtpField(…)`

- `int length = 6`: How many characters the code has.
- `RawOtpController? controller`: The code; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called with the new code.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether it can be used.
- `String? errorText`: The error text under it.
- `bool obscureText = false`: Whether the characters are hidden.
- `String? semanticLabel`: The name for a screen reader; null takes `TermLocalizations.oneTimeCodeLabel`.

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
import 'package:terminal_ui/terminal_ui.dart';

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
        TermOtpField(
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
