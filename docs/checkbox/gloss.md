# Checkbox in Gloss

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/gloss.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/gloss.md) for several choices under one question.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Request a receipt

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

void main() => runApp(
  const GlossApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader, where no text beside it gives one.
- `value`: Whether it is checked; null is mixed, with `tristate`.
- `onChanged`: Called with the next value; null disables the checkbox.

API: [GlossCheckbox](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
