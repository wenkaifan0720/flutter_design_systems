# Checkbox in Material (Flutter)

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/material.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material.md) for several choices under one question.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Request a receipt

```dart
import 'package:material_ui/material_ui.dart';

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
        CheckboxListTile(
          title: const Text('Email receipt'),
          controlAffinity: ListTileControlAffinity.leading,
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

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: RequestReceipt())),
  ),
);
```

## Parameters

- `value`: Whether the box is checked; null is the mixed state when tristate.
- `onChanged`: Called with the next value; null disables the row.
- `title`: The row's label; a tap on it toggles the box too.
- `controlAffinity`: Puts the box before or after the label.
- `tristate`: Whether the box cycles through a mixed state.

API: [CheckboxListTile](https://pub.dev/documentation/material_ui/latest/material_ui/CheckboxListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
