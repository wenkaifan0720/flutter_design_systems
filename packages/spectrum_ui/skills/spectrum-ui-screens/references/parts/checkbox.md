# Checkbox: `SpectrumCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`SpectrumSwitch`](switch.md) for a setting that changes at once.
- [`SpectrumCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`SpectrumCheckbox(…)`

- `required bool? value`: Whether it is checked; null is partly checked, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `bool tristate = false`: Whether it can be partly checked too, with the value null.
- `bool isError = false`: Whether it has an error, which makes it red.
- `Widget? label`: The label.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether it has the accent colour while it is on, instead of black; when null, as in its form.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `tristate || value != null`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumCheckbox(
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
