# Radio group in Ant Design

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ant.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ant.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ant.md) for a short choice that takes effect at once.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a delivery method

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntRadioGroup<String>(
          labelText: 'Delivery method',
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
  const AntApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The choices, in order.
- `labelOf`: Each choice's words.
- `groupValue`: The one chosen.
- `onChanged`: Called with the choice made; null turns the group off.
- `isEnabled`: Whether a choice can be made; all can when null.
- `direction`: Along the page, or down it.
- `labelText`: The group's name over it.
- `helperText`: A line under it.
- `errorText`: What is wrong, under it in place of `helperText`.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.

API: [AntRadioGroup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its words and whether it is chosen.
- **Direction and type.** Each circle stands at the start of its words, on the right in right-to-left text.
