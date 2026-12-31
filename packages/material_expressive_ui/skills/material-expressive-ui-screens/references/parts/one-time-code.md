# One-time code: `ExpressiveInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`ExpressivePasswordField`](password-field.md) for a secret people keep.
- [`ExpressiveTextField`](text-field.md) for a code whose length can differ.

## How it is made

`ExpressiveInputOtp(…)`

- `int length = 6`: How many characters the code has.
- `TextEditingController? controller`: The controller of the code; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.outlined`: Whether the boxes have a border or are filled.
- `bool rounded = false`: Whether the boxes are rounder.
- `bool numeric = true`: Whether the code has only digits.
- `bool obscureText = false`: Whether the characters are hidden, as for a PIN.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isError = false`: Whether the code is wrong, without a text that says so.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called with the new code.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `ValueChanged<String>? onSubmitted`: Called with the code when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `TextInputAction textInputAction = TextInputAction.done`: The button for done on an on-screen keyboard.
- `List<TextInputFormatter> inputFormatters = const <TextInputFormatter>[]`: Your own rules for what is typed, such as only capitals.
- `Iterable<String> autofillHints = const <String>[AutofillHints.oneTimeCode]`: What autofill can offer.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `length > 0`.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveInputOtp(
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
