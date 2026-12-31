# Radio group: `LedgerRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`LedgerSelect`](select.md) for a longer list.
- [`LedgerCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`LedgerSegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`LedgerRadio<T>(…)`

- `required T value`: The value it stands for.
- `T? groupValue`: The chosen value, without a `RadioGroup`.
- `ValueChanged<T?>? onChanged`: Called with `value` when it is chosen, without a `RadioGroup`; null disables it.
- `bool? enabled`: Whether it can be chosen; null: always in a `RadioGroup`, and otherwise with `onChanged`.
- `bool toggleable = false`: Whether pressing the chosen one clears the choice.
- `Widget? label`: The text beside it.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? leading`: What is between the button and the label, such as a colour; a screen reader doesn't read it.
- `bool isError = false`: Whether the choice is wrong: it is red.

## Its pieces

`LedgerFieldset(…)`: Controls that answer one question, with one label, help text and error text.

- `required List<Widget> children`: The controls.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether an answer is required.
- `bool enabled = true`: Whether it can be used.
- `Axis direction = Axis.vertical`: Whether the controls are below each other or side by side.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          child: LedgerFieldset(
            labelText: 'Delivery method',
            children: [
              for (final name in const ['Pickup', 'Courier'])
                LedgerRadio<String>(value: name, label: Text(name)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
