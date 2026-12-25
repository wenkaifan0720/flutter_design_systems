# Checkbox: `FrostedCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`FrostedSwitch`](switch.md) for a setting that changes at once.
- [`FrostedCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`FrostedCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required String semanticLabel`: Names the choice.
- `ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `bool error = false`: Whether what it stands for is wrong as it is (a term not agreed to): its mark is printed in the over text colour, and a screen reader hears it.
- `bool tristate = false`: Whether a press may leave it mixed, as `Checkbox(tristate:)` does.
- `FocusNode? focusNode`
- `bool autofocus = false`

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
