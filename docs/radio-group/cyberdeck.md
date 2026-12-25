# Radio group in Cyberdeck

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cyberdeck.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cyberdeck.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cyberdeck.md) for a short choice that takes effect at once.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a delivery method

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        // The group already announces its name.
        const ExcludeSemantics(
          child: CyberdeckFieldLabel(Text('Delivery method')),
        ),
        CyberdeckRadioGroup<String>(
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
  const CyberdeckApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The choices.
- `groupValue`: The chosen one.
- `labelOf`: A choice's label.
- `onChanged`: Called with a new choice; null turns the group off.
- `isEnabled`: Whether a choice can be chosen.
- `direction`: A column of choices, or a row that wraps.
- `semanticLabel`: The group's name, for a screen reader.
- `style`: Overrides for the radios, over `CyberdeckThemeData.radioStyle`.

API: [CyberdeckRadioGroup](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
