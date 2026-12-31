# Checkbox: `GlossCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`GlossSwitch`](switch.md) for a setting that changes at once.
- [`GlossCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`GlossCheckbox(…)`

- `required bool? value`: Whether it is checked; null is mixed, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null disables the checkbox.
- `bool tristate = false`: Whether pressing goes through the mixed state too.
- `bool isError = false`: Whether it has an error: the border is red, and a screen reader says so.
- `String? semanticLabel`: The name for a screen reader, where no text beside it gives one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `tristate || value != null`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossCheckbox(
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
