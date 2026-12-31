# Password field: `BrutalPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`BrutalCodeField`](one-time-code.md) for a code that is used once.
- [`BrutalTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`BrutalPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: The text in the empty field.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `ValueChanged<String>? onChanged`: Called on every change of the text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `TextInputAction? textInputAction`: What Enter does on a phone's keyboard, such as "Next".
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What the device can fill in: a saved password, or a new one.
- `List<TextInputFormatter>? inputFormatters`: Change each text as it is typed.
- `bool enabled = true`: Whether the field is enabled.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `(String, String)? revealLabels`: The names of the button while the password is hidden and while it is shown; null uses those in the user's language.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, instead of the usual action, which leaves the field; for example to go to the next field.
- `Widget Function(Widget)? decorate`: Puts your own semantics around the input, instead of the name and the hint of the field, as for a form package that names its fields itself.
- `Widget Function(Widget)? failureLine`: Builds something around the error text, instead of announcing it, as for a form package that does so itself.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalPasswordField(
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
