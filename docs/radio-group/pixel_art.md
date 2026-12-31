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

- `options`: The options, in order.
- `groupValue`: The chosen option; null for none.
- `labelOf`: The label of an option.
- `onChanged`: Called with the option that is chosen; null disables all of them.
- `isEnabled`: Whether an option can be chosen; all of them when null.
- `direction`: Whether the options are below each other or side by side.
- `semanticLabel`: The name for a screen reader.
- `errorText`: The error text under it; null when there is no error.
- `style`: Its style, over `PixelThemeData.radioStyle`.

API: [PixelRadioGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its words and whether it is chosen.
- **Direction and type.** Each circle stands at the start of its words, on the right in right-to-left text.
