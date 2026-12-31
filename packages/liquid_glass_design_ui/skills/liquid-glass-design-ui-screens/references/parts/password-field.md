# Password field: `GlassPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`GlassOtpField`](one-time-code.md) for a code that is used once.
- [`GlassTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`GlassPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawPasswordController? passwordController`: Whether the password shows, for an app that shows or hides it itself; the field keeps its own when null.
- `String? hintText`: Shown while it is empty.
- `GlassTextFieldStyle? fieldStyle`: The grey capsule, AppKit's box, glass or no box; null for the one that suits the device.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool hideOnBlur = true`: Whether a password that shows hides again when the user leaves the field.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the platform's autofill may put in it: a password, or `AutofillHints.newPassword` where one is made.
- `ValueChanged<String>? onChanged`: Called on every change of the password.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when editing is done.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: What was wrong with the password, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

`RawPasswordController(…)`: Holds whether a password is hidden.

- `bool obscured = true`: Whether the password is hidden.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassPasswordField(
          semanticLabel: 'Sample password',
          hintText: 'Password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
