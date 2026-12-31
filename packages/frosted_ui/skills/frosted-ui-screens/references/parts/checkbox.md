# Checkbox: `FrostedCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`FrostedSwitch`](switch.md) for a setting that changes at once.
- [`FrostedCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`FrostedCheckbox(…)`

- `required bool? value`: Whether it is checked; null for partly, as for a checkbox that selects several others.
- `required String semanticLabel`: Its name for a screen reader.
- `ValueChanged<bool?>? onChanged`: Called with the next value; null disables it.
- `bool error = false`: Whether it has an error, which makes the mark red and is read by a screen reader.
- `bool tristate = false`: Whether a press also goes to partly checked.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `tristate || value != null`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedCheckbox(
          semanticLabel: 'Email receipt',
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
