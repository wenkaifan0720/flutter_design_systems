# Radio group: `CyberdeckRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`CyberdeckSelect`](select.md) for a longer list.
- [`CyberdeckCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`CyberdeckSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`CyberdeckRadioGroup<T>(…)`

- `required List<T> options`: The options in their order.
- `required T? groupValue`: The chosen option.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the new option; null disables all of them.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what is beside the radio button; null shows the `labelOf` text.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `Widget? Function(T)? secondaryOf`: What is after the label of an option, such as a `CyberdeckPaletteSwatch`; null for nothing.
- `Axis direction = Axis.vertical`: Whether they are below each other or beside each other.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it.

## Its pieces

`CyberdeckFieldLabel(label, …)`: The label above a field.

- `Widget label`: The label.
- `bool enabled = true`: Whether the field can be used.
- `bool isError = false`: Whether the field has an error.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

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
```
