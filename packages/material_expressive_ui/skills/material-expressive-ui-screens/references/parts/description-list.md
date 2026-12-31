# Description list: `ExpressiveDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`ExpressiveTable`](table.md) for the facts of several things.
- [`ExpressiveFormField`](form-field.md) for values people can change.
- [`ExpressiveStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`ExpressiveDescriptionList(…)`

- `required List<ExpressiveDescriptionItem> items`: The labels and values, in order.
- `bool dividers = true`: Whether there are lines between the rows.

## Its pieces

`ExpressiveDescriptionItem(term, value)`: A term and its value, in an `ExpressiveDescriptionList`.

- `Widget term`: The term.
- `Widget value`: The value.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveDescriptionList(
            items: [
              ExpressiveDescriptionItem(
                Text('Room'),
                Text(second ? 'Loft' : 'Hall'),
              ),
              ExpressiveDescriptionItem(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
