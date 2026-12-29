# Radio group in Liquid Glass

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/liquid_glass.md) for a short choice that takes effect at once.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a delivery method

A Mac’s radio buttons, larger on a phone. The group is one Tab stop, and the arrow keys move the choice, as on a Mac.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassRadioGroup<String>(
          label: const Text('Delivery method'),
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value ?? delivery),
          children: const [
            GlassRadio(value: 'Pickup', label: Text('Pickup')),
            GlassRadio(value: 'Courier', label: Text('Courier')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `groupValue`: The value chosen; null: none.
- `onChanged`: Called with the value a radio button chooses.
- `children`: The radio buttons.
- `label`: What the group asks, before the buttons (after them, right to left), on the first one's line.
- `axis`: One under another, or side by side.
- `size`: How large its buttons are drawn.
- `GlassRadio`: One radio button: what it chooses and its words.

API: [GlassRadioGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
