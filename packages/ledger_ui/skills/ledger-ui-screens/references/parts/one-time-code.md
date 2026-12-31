# One-time code: `LedgerCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`LedgerPasswordField`](password-field.md) for a secret people keep.
- [`LedgerTextField`](text-field.md) for a code whose length can differ.

## How it is made

`LedgerCodeField(…)`

- `int length = 6`: How many digits the code has.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `RawOtpController? controller`: Holds the code; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool obscureText = false`: Whether to show a dot for each digit.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the `labelText`.
- `ValueChanged<String>? onChanged`: Called with the new code.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.

Has to be true: `length >= 1`.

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
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCodeField(
          labelText: 'Verification code',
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
