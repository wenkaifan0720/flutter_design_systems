# Checkbox in Art Deco

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/lacquer.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md) for several choices under one question.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Request a receipt

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerCheckbox(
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

void main() => runApp(
  const LacquerApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is checked.
- `onChanged`: Called with the new value; null disables it.
- `tristate`: Whether it can be partly checked too, with the value null.
- `semanticLabel`: The name for a screen reader.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `LacquerThemeData.checkboxStyle`, then `LacquerThemeData.toggleStyle`.

API: [LacquerCheckbox](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
