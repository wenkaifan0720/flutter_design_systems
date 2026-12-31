# Password field: `ExpressivePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ExpressiveInputOtp`](one-time-code.md) for a code that is used once.
- [`ExpressiveTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`ExpressivePasswordField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool hideOnBlur = false`: Whether the password is hidden again when the field loses the focus.
- `Iterable<String> autofillHints = const <String>[AutofillHints.password]`: What a password manager can fill in.
- `TextInputAction? textInputAction`: The button for done on an on-screen keyboard.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Enter.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns the error text, or null when the text is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, only with the `Form`.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressivePasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
