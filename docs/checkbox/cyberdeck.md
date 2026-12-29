# Checkbox in Cyberpunk

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cyberdeck.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cyberdeck.md) for several choices under one question.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Request a receipt

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCheckbox(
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
  const CyberdeckApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is checked; null for a mixed value when `tristate`.
- `onChanged`: Called with the next value; null turns it off.
- `tristate`: Whether a press passes through a mixed value.
- `isError`: Whether it is in error: its line in the error colour.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `CyberdeckThemeData.checkboxStyle`.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes focus when it first appears.

API: [CyberdeckCheckbox](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
