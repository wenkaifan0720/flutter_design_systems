# Password field: `CyberdeckPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`CyberdeckOtpField`](one-time-code.md) for a code that is used once.
- [`CyberdeckTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`CyberdeckPasswordField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `RawPasswordController? revealController`: Shows and hides the password from outside.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while it is empty, in place of `hintText`.
- `Widget? helper`: A widget under it for help, in place of `helperText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called on Enter.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawPasswordController(…)`: Holds whether a password is hidden.

- `bool obscured = true`: Whether the password is hidden.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckPasswordField(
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
