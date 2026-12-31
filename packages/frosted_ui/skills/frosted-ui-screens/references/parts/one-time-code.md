# One-time code: `FrostedInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`FrostedPasswordField`](password-field.md) for a secret people keep.
- [`FrostedTextField`](text-field.md) for a code whose length can differ.

## How it is made

`FrostedInputOtp(…)`

- `int length = 6`: How many characters the code has.
- `String? labelText`: The label above the boxes.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `ValueChanged<String>? onChanged`: Called when the code changes.
- `ValueChanged<String>? onCompleted`: Called with the code when all boxes are full.
- `ValueChanged<String>? onSubmitted`: Called with the code at the action button of the on-screen keyboard.
- `RawOtpController? controller`: The controller of the code; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? errorText`: The error message below it; null for none.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `bool obscureText = false`: Whether the characters are shown as dots.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `bool enabled = true`: Whether it can be used.
- `TextInputType keyboardType = TextInputType.number`: The type of the on-screen keyboard: digits, or `TextInputType.text` for letters too.
- `List<TextInputFormatter> inputFormatters = const []`: Change or refuse what is typed or pasted, before the code gets it.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What the platform can fill in, as the code from a message.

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
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedInputOtp(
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
