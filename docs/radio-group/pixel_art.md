# Radio group in Pixel

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/pixel_art.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/pixel_art.md) for a short choice that takes effect at once.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a delivery method

Tab to the group and press Down to choose Courier.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        // The field's label names the group.
        PixelField(
          labelText: 'Delivery method',
          child: PixelRadioGroup<String>(
            options: const ['Pickup', 'Courier'],
            groupValue: delivery,
            labelOf: (name) => name,
            onChanged: (value) => setState(() => delivery = value),
          ),
        ),
        const PixelGapY(6),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The choices.
- `groupValue`: The chosen one.
- `labelOf`: A choice's words: its row's label, and its name to a screen reader.
- `onChanged`: Called with a new choice; null turns the group off.
- `isEnabled`: Whether a choice can be chosen; the arrows pass over one that can't.
- `direction`: A column of choices, or a row that wraps.
- `semanticLabel`: The group's name, for a screen reader; here the field's label names it.
- `errorText`: What is wrong, under the choices; every gem shows the error.
- `style`: Overrides for the gems, over the theme's `radioStyle`.

API: [PixelRadioGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
