# Password field: `StudioPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`StudioCodeField`](one-time-code.md) for a code that is used once.
- [`StudioTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`StudioPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill can put in.
- `String? showLabel`: The name of the button while the text is hidden, for a screen reader; null says "Show password" in the user's language.
- `String? hideLabel`: The name of the button while the text shows, for a screen reader; null says "Hide password" in the user's language.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioPasswordField(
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
