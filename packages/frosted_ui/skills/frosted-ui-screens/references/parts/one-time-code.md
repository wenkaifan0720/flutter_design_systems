# One-time code: `FrostedInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`FrostedPasswordField`](password-field.md) for a secret people keep.
- [`FrostedTextField`](text-field.md) for a code whose length can differ.

## How it is made

`FrostedInputOtp(…)`

- `int length = 6`: Number of digits expected.
- `String? labelText`: Names the single code entry.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called with the code once every box is full.
- `ValueChanged<String>? onSubmitted`: Called with the code when the keyboard's action key sends it.
- `RawOtpController? controller`: The code's controller, when the caller holds it.
- `FocusNode? focusNode`: The field's focus.
- `String? errorText`: What is wrong, under the boxes.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `String? helperText`: The help line under the boxes.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `bool obscureText = false`: Whether each figure shows as a dot.
- `bool autofocus = false`: Whether it takes focus on its first frame.
- `bool enabled = true`: Whether it takes input.
- `TextInputType keyboardType = TextInputType.number`: The keyboard to raise: figures, or `TextInputType.text` for letters too.
- `List<TextInputFormatter> inputFormatters = const []`: Run over what is typed or pasted, before the code keeps its figures.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What the platform may fill the boxes with (the code from a message).

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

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
