# Password field: `NeumorphicPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`NeumorphicInputOtp`](one-time-code.md) for a code that is used once.
- [`NeumorphicTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`NeumorphicPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether it can be used.
- `bool newPassword = false`: Whether it is for a new password: autofill then offers one, and not a saved one.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicPasswordField(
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
