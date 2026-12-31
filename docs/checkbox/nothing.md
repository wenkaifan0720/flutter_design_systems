# Checkbox in Nothing OS

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/nothing.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/nothing.md) for several choices under one question.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Request a receipt

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingCheckbox(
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
  const NothingApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is on; null is the third value of `tristate`.
- `onChanged`: Called with the new value; null disables it.
- `label`: The label beside it, which can be pressed too.
- `semanticLabel`: The name for a screen reader; null reads the `label`.
- `tristate`: Whether it can be null.
- `isError`: Whether it is marked as an error.

API: [NothingCheckbox](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
