# Password field: `FrostedPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`FrostedInputOtp`](one-time-code.md) for a code that is used once.
- [`FrostedTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`FrostedPasswordField(…)`

- `String? labelText`: Identifies the password even when the entry is concealed.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? value`: The password, when the page owns it.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called on Return.
- `TextEditingController? controller`: The text's controller, when the caller holds it.
- `FocusNode? focusNode`: The field's focus.
- `String? hintText`: The placeholder.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus on its first frame.
- `bool newPassword = false`: Whether it is a new password (autofill offers to make one).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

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
