# Radio group in Polariscope

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/polariscope.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/polariscope.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/polariscope.md) for a short choice that takes effect at once.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a delivery method

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeRadioGroup<String>(
          legendText: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `labelOf`: An option's words.
- `groupValue`: The option chosen.
- `onChanged`: Called with the option chosen; null turns the group off.
- `isEnabled`: Whether an option can be chosen.
- `legendText`: The question, above the radios.
- `helperText`: A line of help under them.
- `errorText`: What is wrong, under them.
- `required`: Whether a choice must be made (the legend says so to a screen reader).
- `direction`: Whether the radios stand in a column or wrap along a row.
- `semanticLabel`: What a screen reader calls the group when there is no `legendText`.

API: [PolariscopeRadioGroup](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
