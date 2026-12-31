# Password field: `CarbonPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`CarbonOtpField`](one-time-code.md) for a code that is used once.
- [`CarbonTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`CarbonPasswordField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill can offer.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonPasswordField(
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
