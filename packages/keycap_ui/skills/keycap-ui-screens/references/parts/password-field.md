# Password field: `KeycapPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`KeycapOtpField`](one-time-code.md) for a code that is used once.
- [`KeycapTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`KeycapPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawPasswordController? passwordController`: Shows and hides the text from your code; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the platform can fill in: a password by default.
- `bool enabled = true`: Whether it can be used.

## Its pieces

`RawPasswordController(…)`: Holds whether a password is hidden.

- `bool obscured = true`: Whether the password is hidden.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapPasswordField(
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
