# Radio group in Mac OS 9

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/mac_os_9.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/mac_os_9.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/mac_os_9.md) for a short choice that takes effect at once.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a delivery method

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9RadioGroup<String>(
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
  const MacOs9App(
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

API: [MacOs9RadioGroup](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9RadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its label and whether it is chosen.
- **Direction and type.** Each circle is at the start of its label, on the right in right-to-left text.
