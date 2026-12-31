# Password field: `ComicPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ComicInputOtp`](one-time-code.md) for a code that is used once.
- [`ComicTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`ComicPasswordField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: A hint while it is empty.
- `String? helperText`: A text below the field.
- `String? errorText`: The error text under it, in place of `helperText`; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `bool hideOnBlur = false`: Whether the password is hidden again when the field loses the focus.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What a password manager can fill in.
- `TextInputAction? textInputAction`: What the Enter key of an on-screen keyboard does.
- `String? showLabel`: The name of the button that shows the password, for a screen reader; "Show password" in the app's language when null.
- `String? hideLabel`: The name of the button that hides it, for a screen reader; "Hide password" in the app's language when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicPasswordField(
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
