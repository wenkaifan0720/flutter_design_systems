# Password field: `AppliancePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ApplianceOtpField`](one-time-code.md) for a code that is used once.
- [`ApplianceTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`AppliancePasswordField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it; null uses `ApplianceLocalizations.passwordLabel`, "Password", when there is no `label`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the field has an error.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `TextInputAction? textInputAction`: What the Enter key of the keyboard does.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the password manager can fill in.
- `bool hideOnBlur = false`: Whether the text is hidden again when the field loses the focus.
- `bool enabled = true`: Whether it can be used.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        AppliancePasswordField(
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
