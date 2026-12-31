# One-time code: `NeumorphicInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`NeumorphicPasswordField`](password-field.md) for a secret people keep.
- [`NeumorphicTextField`](text-field.md) for a code whose length can differ.

## How it is made

`NeumorphicInputOtp(…)`

- `int length = 6`: How many characters the code has.
- `TextEditingController? controller`: The code; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called when the code changes.
- `ValueChanged<String>? onCompleted`: Called with the code when its last character is typed.
- `ValueChanged<String>? onSubmitted`: Called with the code when it is submitted, even if it isn't complete.
- `VoidCallback? onEditingComplete`: Called when the code is submitted.
- `TextInputAction textInputAction = TextInputAction.done`: The action button of the on-screen keyboard.
- `TextInputType keyboardType = TextInputType.number`: The keyboard to show.
- `List<TextInputFormatter> inputFormatters = const []`: Rules for what can be typed, such as only capital letters.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What autofill can offer; a code from a text message unless you set it.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscure = false`: Whether the characters show as dots.

Has to be true: `length > 0 && length <= 12`.

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicInputOtp(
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
