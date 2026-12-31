# Radio group: `ComicRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ComicSelect`](select.md) for a longer list.
- [`ComicCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ComicSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ComicRadioGroup<T>(…)`

- `required String labelText`: The label.
- `required List<ComicRadio<T>> options`: The options, in order.
- `T? groupValue`: The selected option; null for none.
- `ValueChanged<T>? onChanged`: Called with the new value; null disables all of them.
- `String? errorText`: The error text below the options; null when there is no error.

## Its pieces

`ComicRadio<T>(value, label, …)`: An option of a `ComicRadioGroup`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? noteWidget`: The note as a widget, shown in place of `note`.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `String? note`: A quieter text below the label, which a screen reader reads as a hint.
- `Widget? leading`: Something before the label, such as a few colours.
- `bool enabled = true`: Whether it can be selected.

## Choose a delivery method

Choose Pickup or Courier. The line below names the one that is chosen.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicRadioGroup<String>(
          labelText: 'Delivery method',
          groupValue: delivery,
          options: const [
            ComicRadio('Pickup', 'Pickup'),
            ComicRadio('Courier', 'Courier'),
          ],
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
