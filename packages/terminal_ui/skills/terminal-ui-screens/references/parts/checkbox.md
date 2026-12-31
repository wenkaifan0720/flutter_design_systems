# Checkbox: `TermCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`TermSwitch`](switch.md) for a setting that changes at once.
- [`TermCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`TermCheckbox(…)`

- `required bool? value`: Whether it is checked; null, with `tristate`, for one that is partly checked.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `Widget? label`: The text after it; null for only the box.
- `String? semanticLabel`: The name for a screen reader, in place of the `label`.
- `bool tristate = false`: Whether `value` can be null, for a checkbox that is partly checked.
- `bool isError = false`: Whether it is shown as wrong.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `tristate || value != null`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class RequestReceipt extends StatefulWidget {
  const RequestReceipt({super.key});

  @override
  State<RequestReceipt> createState() => _RequestReceiptState();
}

class _RequestReceiptState extends State<RequestReceipt> {
  bool receipt = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermCheckbox(
          label: Text('Email receipt'),
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
        ),
        const SizedBox(height: 12),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}
```
