# Radio group: `SpectrumRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`SpectrumPicker`](select.md) for a longer list.
- [`SpectrumCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`SpectrumSegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`SpectrumRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The selected option; null for none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables all of them.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the label of an option, instead of `labelOf`.
- `bool Function(T)? isEnabled`: Whether an option can be selected; all can when null.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether it has the accent colour while it is on, instead of black; when null, as in its form.
- `bool required = false`: Whether one must be selected.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumRadioGroup<String>(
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
```
