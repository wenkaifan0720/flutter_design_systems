# Radio group: `TermRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`TermSelect`](select.md) for a longer list.
- [`TermCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`TermToggleGroup`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`TermRadio<T>(…)`

- `required T value`: The value it stands for.
- `T? groupValue`: The chosen value, for a radio button without a `RadioGroup`.
- `ValueChanged<T?>? onChanged`: Called with `value` when it is chosen, for a radio button without a `RadioGroup`; null disables it.
- `bool? enabled`: Whether it can be chosen; null: it can in a `RadioGroup`, or if it has an `onChanged`.
- `Widget? label`: The text after it; null for only the button.
- `String? semanticLabel`: The name for a screen reader, in place of the `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? trailing`: What is after the `label`, such as a colour.
- `bool isError = false`: Whether it is shown as wrong.

Used with it: [`TermFieldset`](rows-and-forms.md).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        RadioGroup<String>(
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value!),
          child: RawRadioGroupTraversal<String>(
            child: TermFieldset(
              labelText: 'Delivery method',
              children: [
                for (final name in const ['Pickup', 'Courier'])
                  TermRadio<String>(value: name, label: Text(name)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
