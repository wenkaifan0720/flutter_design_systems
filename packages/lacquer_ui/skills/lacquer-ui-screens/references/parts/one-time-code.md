# One-time code: `LacquerOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`LacquerPasswordField`](password-field.md) for a secret people keep.
- [`LacquerTextField`](text-field.md) for a code whose length can differ.

## How it is made

`LacquerOtpField(…)`

- `int length = 6`: The number of characters.
- `RawOtpController? controller`: The code; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called when the code changes.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `bool enabled = true`: Whether it can be used.
- `bool error = false`: Whether the code was wrong; it then has a red mark at its end.
- `bool obscureText = false`: Whether the characters are hidden.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; `RawWidgetsLocalizations.oneTimeCodeLabel` when null.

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
```
