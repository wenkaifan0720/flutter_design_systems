# Password field: `FrostedPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`FrostedInputOtp`](one-time-code.md) for a code that is used once.
- [`FrostedTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`FrostedPasswordField(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? value`: The password, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the password changes.
- `ValueChanged<String>? onSubmitted`: Called at Enter.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `bool newPassword = false`: Whether it is for a new password.

Has to be true: `labelText != null || label != null`.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedPasswordField(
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
