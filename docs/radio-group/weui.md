# Radio group in WeUI

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/weui.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/weui.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/weui.md) for a short choice that takes effect at once.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose a delivery method

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeRadioGroup<String>(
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
  const WeApp(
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
- `labelText`: The group's name over it.
- `helperText`: A line under it.
- `errorText`: What is wrong, under it in place of `helperText`.
- `direction`: Down the page, or along it.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.
- `itemBuilder`: Draws a choice's words in place of `labelOf`'s.

API: [WeRadioGroup](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group once, at the chosen answer, and the arrow keys choose another.
- **Screen readers.** Give the group its question as a name. Each answer is read with its words and whether it is chosen.
- **Direction and type.** Each circle stands at the start of its words, on the right in right-to-left text.
