# Description list: `NothingDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`NothingTable`](table.md) for the facts of several things.
- [`NothingTextField`](form-field.md) for values people can change.
- [`NothingStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`NothingDescriptionList(…)`

- `required List<NothingDescription> items`: The lines in their order.
- `bool stacked = false`: Whether the value is always below its name.

## Its pieces

`NothingDescription(…)`: A name and what belongs to it, in a `NothingDescriptionList`.

- `required Widget term`: The name, such as "Seat".
- `required Widget details`: What belongs to it, such as "14A".

Used with it: [`NothingButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingDescriptionList(
            items: [
              NothingDescription(
                term: const Text('Room'),
                details: Text(second ? 'Loft' : 'Hall'),
              ),
              NothingDescription(
                term: const Text('Day'),
                details: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
