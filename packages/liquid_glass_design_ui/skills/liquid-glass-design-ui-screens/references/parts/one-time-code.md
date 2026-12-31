# One-time code: `GlassOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`GlassPasswordField`](password-field.md) for a secret people keep.
- [`GlassTextField`](text-field.md) for a code whose length can differ.

## How it is made

`GlassOtpField(…)`

- `RawOtpController? controller`: Holds the code, when the app does; it disposes it.
- `int length = 6`: How many boxes, when there is no `controller`.
- `ValueChanged<String>? onChanged`: Called with the code as it changes.
- `ValueChanged<String>? onCompleted`: Called once each time every box is filled.
- `bool verified = false`: Whether the code was found right: a tick shows beside the boxes.
- `String? verifiedLabel`: What a screen reader hears as the tick comes; null: "Done" in the app's language.
- `String? errorText`: Why the code was wrong; the boxes empty when it is given, and it shows below them until a character is typed.
- `bool enabled = true`: Whether it can be used.
- `bool obscureText = false`: Whether the characters are hidden (a PIN).
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? semanticLabel`: What a screen reader calls it; null: "one-time code" in the app's language.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

`RawOtpController(…)`: Holds the code of a `RawOtpField`.

- `required int length`: The number of characters.
- `String initialValue = ''`: The value at first.
- `RegExp? allowed`: Which characters it takes; digits by default.
- `TextEditingController? text`: The text controller behind the boxes.

Has to be true: `length > 0`.

## Enter a code

Type or paste 1234. The text below counts the digits, and says when the code is complete. Delete a digit, and it counts again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          verified: digits == 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const SizedBox(height: 12),
        Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
      ],
    ),
  );
}
```
