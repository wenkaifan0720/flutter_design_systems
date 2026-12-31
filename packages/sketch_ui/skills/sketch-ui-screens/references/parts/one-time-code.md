# One-time code: `SketchOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`SketchPasswordField`](password-field.md) for a secret people keep.
- [`SketchTextField`](text-field.md) for a code whose length can differ.

## How it is made

`SketchOtpField(…)`

- `int length = 6`: The number of digits.
- `RawOtpController? controller`: The code; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called when the code changes.
- `ValueChanged<String>? onCompleted`: Called with the complete code.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool obscureText = false`: Whether the digits show as dots.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null says "One-time code" in the user's language.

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
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchOtpField(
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
