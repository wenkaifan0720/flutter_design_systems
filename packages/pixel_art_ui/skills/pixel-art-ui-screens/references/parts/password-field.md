# Password field: `PixelPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`PixelOtpField`](one-time-code.md) for a code that is used once.
- [`PixelTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`PixelPasswordField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill can offer.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const PixelGapY(6),
        PixelText(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
