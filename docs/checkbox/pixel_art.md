# Checkbox in Pixel

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/pixel_art.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md) for several choices under one question.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Request a receipt

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelCheckbox(
          semanticLabel: 'Email receipt',
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
        ),
        const PixelGapY(6),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `semanticLabel`: What it checks, for a screen reader.
- `value`: Checked, unchecked, or (with tristate) null for mixed.
- `onChanged`: Called with the next value; null turns the checkbox off.
- `tristate`: Whether a press passes through mixed.
- `isError`: Whether it is in error: its edge, or its key, turns the danger colour.
- `label`: Its words beside the box; the row is then the target, and the words its name.

API: [PixelCheckbox](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
