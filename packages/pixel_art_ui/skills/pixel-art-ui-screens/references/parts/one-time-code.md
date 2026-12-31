# One-time code: `PixelOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`PixelPasswordField`](password-field.md) for a secret people keep.
- [`PixelTextField`](text-field.md) for a code whose length can differ.

## How it is made

`PixelOtpField(…)`

- `int length = 6`: How many digits the code has.
- `RawOtpController? controller`: The controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called with the digits typed so far.
- `ValueChanged<String>? onCompleted`: Called with the code when it is complete.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool obscureText = false`: Whether the digits are hidden.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`; "One-time code" in the app's language when null.

## Its pieces

`RawOtpController(…)`: Holds the code of a `RawOtpField`.

- `required int length`: The number of characters.
- `String initialValue = ''`: The value at first.
- `RegExp? allowed`: Which characters it takes; digits by default.
- `TextEditingController? text`: The text controller behind the boxes.

Has to be true: `length > 0`.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const PixelGapY(6),
        PixelText(
          digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
        ),
      ],
    ),
  );
}
```
