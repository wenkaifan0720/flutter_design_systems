# Radio group in Minimal

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/minimal.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/minimal.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/minimal.md) for a short choice that takes effect at once.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Choose a delivery method

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            MinimalRadioOption(value: 'Pickup', label: Text('Pickup')),
            MinimalRadioOption(value: 'Courier', label: Text('Courier')),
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
  const MinimalApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options.
- `value`: The value of the chosen option; null when there is none.
- `onChanged`: Called with the value that is chosen; null only shows the choice.

API: [MinimalRadioGroup](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its label and whether it is chosen.
- **Direction and type.** Each circle is at the start of its label, on the right in right-to-left text.
