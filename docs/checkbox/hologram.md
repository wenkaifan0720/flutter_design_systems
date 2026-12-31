# Checkbox in Hologram

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hologram.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md) for several choices under one question.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Request a receipt

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramCheckbox(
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

void main() => runApp(
  const HologramApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is ticked; null shows a dash, only with `tristate`.
- `onChanged`: Called with the new value; null disables it.
- `label`: The label beside it.
- `tristate`: Whether null is one of its values.
- `isError`: Whether it shows an error, in the danger colour.
- `semanticLabel`: The name for a screen reader, when there is no `label`.

API: [HologramCheckbox](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
