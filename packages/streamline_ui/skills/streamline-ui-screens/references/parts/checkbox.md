# Checkbox: `StreamlineCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`StreamlineSwitch`](switch.md) for a setting that changes at once.
- [`StreamlineCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`StreamlineCheckbox(…)`

- `required bool? value`: Whether it is checked; null is neither, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the next value when pressed; null disables it.
- `bool tristate = false`: Whether a press on a checked one makes it null before it is unchecked.
- `bool isError = false`: Whether it shows an error, with a mark after the label.
- `Widget? label`: The label beside it, which can be pressed too.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `tristate || value != null`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineCheckbox(
          label: const Text('Email receipt'),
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
