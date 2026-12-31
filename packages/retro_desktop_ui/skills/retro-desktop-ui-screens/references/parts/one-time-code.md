# One-time code: `RetroDesktopInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`RetroDesktopPasswordField`](password-field.md) for a secret people keep.
- [`RetroDesktopTextField`](text-field.md) for a code whose length can differ.

## How it is made

`RetroDesktopInputOtp(…)`

- `required String labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `int length = 6`: How many characters the code has.
- `TextEditingController? controller`: The text controller, which holds the code; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called with the code after each character.
- `ValueChanged<String>? onSubmitted`: Called with the code when the keyboard's action button is pressed.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the characters are hidden, as for a PIN.
- `TextInputAction textInputAction = TextInputAction.done`: The keyboard's action button.
- `ValueChanged<String>? onCompleted`: Called with the code when its last character is typed.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed.
- `List<TextInputFormatter> inputFormatters = const []`: Rules for what can be typed, such as only capital letters.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What autofill can offer; a code from a text message unless you set it.

Has to be true: `length > 0`.

Used with it: [`RetroDesktopSurface`](page.md).

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopInputOtp(
            labelText: 'Verification code',
            length: 4,
            onChanged: (value) => setState(() => digits = value.length),
          ),
          const SizedBox(height: 12),
          Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
        ],
      ),
    ),
  );
}
```
