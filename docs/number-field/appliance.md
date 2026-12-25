# Number field in Appliance

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/appliance.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/appliance.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/appliance.md) for digits that are not an amount, such as a phone number.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Choose a quantity

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceStepper(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `semanticLabel`: Identifies the quantity being adjusted.
- `min`: Smallest quantity allowed.
- `max`: Largest quantity allowed.
- `value`: Current number of copies.
- `onChanged`: Keeps the field and the total in sync.

API: [ApplianceStepper](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceStepper-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.
