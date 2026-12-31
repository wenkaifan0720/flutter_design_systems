# Radio group: `BrutalRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`BrutalSelect`](select.md) for a longer list.
- [`BrutalCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`BrutalSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`BrutalRadio<T>(…)`

- `required T value`: The value it stands for.
- `T? groupValue`: The selected value, outside of a `RadioGroup`.
- `ValueChanged<T?>? onChanged`: Called with `value` when it is selected, outside of a `RadioGroup`, where null disables it.
- `bool? enabled`: Whether it can be selected; null means yes in a `RadioGroup`, and outside of one when `onChanged` is set.
- `String? semanticLabel`: The name for a screen reader, when no label beside it says it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`BrutalFormField`](form-field.md).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
            child: BrutalFormField(
              labelText: 'Delivery method',
              mergeSemantics: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final name in const ['Pickup', 'Courier'])
                    // A press on the words chooses too.
                    MergeSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => delivery = name),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            // The row takes the press, so the circle needs no
                            // room beside it.
                            RawTapTargetScope(
                              targets: const RawTapTargets(touch: Size(24, 40)),
                              child: BrutalRadio<String>(value: name),
                            ),
                            Flexible(child: Text(name)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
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
