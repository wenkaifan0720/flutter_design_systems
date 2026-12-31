# Password field: `LedgerPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`LedgerCodeField`](one-time-code.md) for a code that is used once.
- [`LedgerTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`LedgerPasswordField(…)`

- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool isRequired = false`: Whether something must be typed.
- `bool enabled = true`: Whether it can be used.
- `bool hideOnBlur = false`: Whether a password that is shown is hidden again when the field loses the focus.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill can offer.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `FormFieldValidator<String>? validator`: Checks the text in a form and returns an error text, or null when it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerPasswordField(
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
