# Radio group in IBM Carbon

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md) for a short choice that takes effect at once.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a delivery method

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonRadioGroup<String>(
          semanticLabel: 'Delivery method',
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
  const CarbonApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options.
- `groupValue`: The chosen option; null when there is none.
- `labelOf`: The label of an option.
- `onChanged`: Called with the option that is chosen; null disables all of them.
- `isEnabled`: Whether an option can be used; null for all of them.
- `direction`: Whether the radios stand below each other or in a row, which continues on the next line when it is full.
- `semanticLabel`: The name for a screen reader, when there is no `legendText`.
- `secondaryOf`: Something after the label of an option, such as a `CarbonPaletteSwatch`; null for none.
- `legendText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `style`: Its style, over `CarbonThemeData.radioStyle`.

API: [CarbonRadioGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its words and whether it is chosen.
- **Direction and type.** Each circle stands at the start of its words, on the right in right-to-left text.
