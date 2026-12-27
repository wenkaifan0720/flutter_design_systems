# Radio group in One UI

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/one_ui.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/one_ui.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/one_ui.md) for a short choice that takes effect at once.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a delivery method

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneRadioGroup<String>(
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
  const OneApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `labelOf`: The label of an option.
- `groupValue`: The chosen option.
- `onChanged`: Called with the chosen option. Null disables the group.
- `isEnabled`: Decides which options can be chosen.
- `legendText`: The question above the options.
- `helperText`: Help under the options.
- `errorText`: An error message under the options.
- `direction`: Whether the options are in a column, or in a row that wraps.
- `semanticLabel`: The name of the group for a screen reader, when there is no `legendText`.

API: [OneRadioGroup](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
