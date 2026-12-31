# Password field: `RetroDesktopPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`RetroDesktopInputOtp`](one-time-code.md) for a code that is used once.
- [`RetroDesktopTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`RetroDesktopPasswordField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's action button is pressed.
- `bool newPassword = false`: Whether it is for a new password: autofill then offers one, and not a saved one.

Used with it: [`RetroDesktopSurface`](page.md).

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopPasswordField(
            labelText: 'Sample password',
            onChanged: (value) => setState(() => entered = value.isNotEmpty),
          ),
          const SizedBox(height: 12),
          Text(entered ? 'Sample entered' : 'Enter a sample word'),
        ],
      ),
    ),
  );
}
```
