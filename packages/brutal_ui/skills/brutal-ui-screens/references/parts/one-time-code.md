# One-time code: `BrutalCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`BrutalPasswordField`](password-field.md) for a secret people keep.
- [`BrutalTextField`](text-field.md) for a code whose length can differ.

## How it is made

`BrutalCodeField(…)`

- `int length = 6`: The number of characters.
- `RawOtpController? controller`: The code; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the cells, and the name for a screen reader.
- `String? helperText`: The help text below the cells.
- `String? errorText`: The error text below the cells.
- `ValueChanged<String>? onChanged`: Called on every change of the code.
- `ValueChanged<String>? onCompleted`: Called when all cells are filled.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether the field is enabled.
- `bool obscureText = false`: Whether squares are shown instead of the characters.
- `TextInputAction? textInputAction`: What Enter does on a phone's keyboard; null uses "Done".
- `ValueChanged<String>? onSubmitted`: Called with the code when the user presses Enter.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, instead of the usual action, which leaves the field.
- `Widget Function(Widget)? decorate`: Puts your own semantics around the input, instead of the name of the field (`BrutalTextField.decorate`).
- `Widget Function(Widget)? failureLine`: Builds something around the error text, instead of announcing it.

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
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCodeField(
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
