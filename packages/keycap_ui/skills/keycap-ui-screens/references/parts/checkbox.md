# Checkbox: `KeycapCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`KeycapSwitch`](switch.md) for a setting that changes at once.
- [`KeycapCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`KeycapCheckbox(…)`

- `required bool? value`: Whether it is checked; null for partly checked, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `bool tristate = false`: Whether a press can also set it to null, for partly checked.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isError = false`: Whether it shows an error.

Has to be true: `tristate || value != null`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapCheckbox(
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
