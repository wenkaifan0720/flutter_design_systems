# One-time code: `MinimalInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`MinimalPasswordField`](password-field.md) for a secret people keep.
- [`MinimalTextField`](text-field.md) for a code whose length can differ.

## How it is made

`MinimalInputOtp(…)`

- `int length = 6`: How many characters the code has.
- `int? groupSize`: How many boxes are joined; when null, two groups for a `length` of 6 or 8 and one group otherwise.
- `String? labelText`: The label above it, also the name for a screen reader.
- `String? errorText`: The error text under it; the borders turn red.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called as the code changes.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `ValueChanged<String>? onSubmitted`: Called with the code when the keyboard's action button is pressed.
- `List<TextInputFormatter> inputFormatters = const []`: Your own rules for what can be typed, such as capitals only.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What autofill can offer.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the characters are hidden, as for a PIN.
- `TextInputType keyboardType = TextInputType.number`: The keyboard to show; it also decides which characters can be typed.

Has to be true: `length > 0`; `groupSize == null || groupSize > 0`.

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalInputOtp(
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
