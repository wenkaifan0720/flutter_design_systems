# Radio group: `GlassRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`GlassMenuPicker`](select.md) for a longer list.
- [`GlassCheckbox`](checkbox-group.md) when several answers can be chosen.
- [`GlassSegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`GlassRadioGroup<T>(…)`

- `required T? groupValue`: The value chosen; null: none.
- `required ValueChanged<T?>? onChanged`: Called with the value a radio button chooses.
- `required List<Widget> children`: The radio buttons.
- `Widget? label`: What the group asks, before the buttons (after them, right to left), on the first one's line; over them where there is no room for both.
- `Axis axis = Axis.vertical`: One under another, or side by side.
- `GlassControlSize size = GlassControlSize.regular`: How large its buttons are drawn.
- `Brightness? brightness`: Light or dark, for the question and the buttons; the platform's when null.

## Its pieces

`GlassControlSize`: `mini`, `small`, `regular`, `large`

`GlassRadio<T>(…)`: A radio button with its words beside it, as a Mac draws one of SwiftUI's `Picker` in the radio group style: a small grey circle, in the accent colour with a white dot when chosen.

- `required T value`: What it chooses.
- `Widget? label`: Its words, after the circle (before it, right to left).
- `bool enabled = true`: Whether it can be chosen.
- `GlassControlSize? size`: How large it is drawn; its `GlassRadioGroup`'s size when null, else regular.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Brightness? brightness`: Light or dark; its `GlassRadioGroup`'s when null, else the platform's.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassRadioGroup<String>(
          label: const Text('Delivery method'),
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value ?? delivery),
          children: const [
            GlassRadio(value: 'Pickup', label: Text('Pickup')),
            GlassRadio(value: 'Courier', label: Text('Courier')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
