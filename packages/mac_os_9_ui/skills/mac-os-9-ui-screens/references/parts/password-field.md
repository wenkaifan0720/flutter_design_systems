# Password field: `MacOs9PasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`MacOs9OtpField`](one-time-code.md) for a code that is used once.
- [`MacOs9TextField`](text-field.md) for anything that need not be hidden.

## How it is made

`MacOs9PasswordField(…)`

- `TextEditingController? controller`: The text; null lets the field keep it.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: What the empty field shows.
- `String? helperText`: What helps to fill in the field, in small letters under it.
- `String? errorText`: What is wrong with the password, in red under the field.
- `String? semanticLabel`: The name for screen readers, if there is no `labelText`.
- `ValueChanged<String>? onChanged`: Called with the text after each change.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Return.
- `TextInputAction? textInputAction`: The key for Return on a keyboard on the screen.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What a password manager fills in here.
- `bool enabled = true`: Whether the field can be used.
- `bool autofocus = false`: Whether the field takes the focus when it appears.
- `bool hideOnBlur = true`: Whether the password is hidden again when the field loses the focus.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9PasswordField(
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
