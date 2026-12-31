# Radio group in Material 3 Expressive

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material_expressive.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material_expressive.md) for a short choice that takes effect at once.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a delivery method

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            ExpressiveRadioOption(value: 'Pickup', label: Text('Pickup')),
            ExpressiveRadioOption(value: 'Courier', label: Text('Courier')),
          ],
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options.
- `value`: The value of the selected option; when no option has it, none is selected.
- `onChanged`: Called with the value of the option that the user selects; null disables the group.
- `semanticLabel`: The name for a screen reader.

API: [ExpressiveRadioGroup](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its words and whether it is chosen.
- **Direction and type.** Each circle stands at the start of its words, on the right in right-to-left text.
