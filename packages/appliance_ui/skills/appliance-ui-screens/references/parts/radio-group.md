# Radio group: `ApplianceRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ApplianceSelect`](select.md) for a longer list.
- [`ApplianceCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ApplianceSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ApplianceRadio<T>(…)`

- `required T value`: The value it stands for.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`ApplianceRadioGroup`](forms.md).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        const ExcludeSemantics(child: Text('Delivery method')),
        const SizedBox(height: 12),
        ApplianceRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          value: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
