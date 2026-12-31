# Description list: `Fluent2DescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`Fluent2Table`](table.md) for the facts of several things.
- [`Fluent2FormField`](form-field.md) for values people can change.
- [`Fluent2Stat`](stat-tile.md) for the one figure that matters most.

## How it is made

`Fluent2DescriptionList(…)`

- `required List<Fluent2DescriptionItem> properties`: The labels and values, in order.
- `Widget? title`: A heading above the list.
- `Fluent2DescriptionListLayout layout = Fluent2DescriptionListLayout.auto`: Whether the labels are beside the values or above them.
- `bool dividers = false`: Whether there are lines between them.
- `double labelWidth = 128`: The width of the labels when they are beside the values.

## Its pieces

`Fluent2DescriptionItem(label, value, …)`: A label with its value in a `Fluent2DescriptionList`.

- `String label`: The label.
- `String? value`: The value as text.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? child`: Shown instead of `value`, such as a tag.
- `Widget? icon`: An icon before the value.
- `VoidCallback? onPressed`: Called when pressed; null makes it plain text.

`Fluent2DescriptionListLayout`: `auto`, `columns`, `stacked`

Used with it: [`Fluent2Button`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});
  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2DescriptionList(
            properties: [
              Fluent2DescriptionItem('Room', second ? 'Loft' : 'Hall'),
              Fluent2DescriptionItem('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
