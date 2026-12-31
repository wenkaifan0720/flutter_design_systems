# Password field: `MinimalPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`MinimalInputOtp`](one-time-code.md) for a code that is used once.
- [`MinimalTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`MinimalPasswordField(…)`

- `String? labelText`: The label above it.
- `Widget? label`: Custom label content.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Custom hint content.
- `String? helperText`: The help text under it, such as the rules for a new password.
- `Widget? helper`: Custom helper content.
- `String? errorText`: The error text under it.
- `Widget? error`: Custom error content; the border turns red.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool hideOnBlur = false`: Whether the password is hidden again when the field loses the focus.
- `bool newPassword = false`: Whether it is for a new password: the platform then offers a strong one and not the saved one.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalPasswordField(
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
