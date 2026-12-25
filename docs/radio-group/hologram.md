# Radio group in Hologram

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hologram.md) for a short choice that takes effect at once.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a delivery method

The group is one tab stop: the arrow keys move the choice, wrapping at the ends.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The group already says its name.
        ExcludeSemantics(
          child: Text(
            'Delivery method',
            style: HologramTheme.of(context).textTheme.label,
          ),
        ),
        const SizedBox(height: 8),
        HologramRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const [
            HologramRadioOption(value: 'Pickup', label: 'Pickup'),
            HologramRadioOption(value: 'Courier', label: 'Courier'),
          ],
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options: `HologramRadioOption`s, each a value and its words.
- `groupValue`: The chosen value.
- `onChanged`: Called with the value chosen; null turns them all off.
- `semanticLabel`: The question, for a screen reader.
- `direction`: Down a column or along a row.
- `isError`: Whether the group is in error.

API: [HologramRadioGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
