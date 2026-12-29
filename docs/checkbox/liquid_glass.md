# Checkbox in Liquid Glass

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/liquid_glass.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md) for several choices under one question.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Request a receipt

A Mac’s check box. On a phone it is larger, with words as large as those round it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassCheckbox(
          label: const Text('Email receipt'),
          value: receipt,
          onChanged: (next) => setState(() => receipt = next),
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
  const GlassApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Checked (true), clear (false) or mixed (null, with `tristate`).
- `onChanged`: Called with the new value when it is tapped: true for a clear or a mixed box, false for a checked one.
- `tristate`: Whether `value` may be null, drawn mixed.
- `label`: Its words, after the box (before it, right to left).
- `size`: How large it is drawn.
- `semanticLabel`: What a screen reader calls it; its `label`'s words when null.
- `focusNode`: Its focus node, when the caller moves focus itself.
- `autofocus`: Whether it takes the focus when it is first shown.

API: [GlassCheckbox](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the box, and Space checks or clears it.
- **Screen readers.** The box is read with its words and whether it is checked.
- **Direction and type.** The box stands at the start of its words, on the right in right-to-left text. Long words wrap beside it.
