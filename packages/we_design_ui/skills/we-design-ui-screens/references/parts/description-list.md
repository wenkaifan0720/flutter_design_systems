# Description list: `WeDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`WeTable`](table.md) for the facts of several things.
- [`WeTextField`](form-field.md) for values people can change.
- [`WeStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`WeDescriptionList(…)`

- `required List<WeDescription> items`: The rows, in order.
- `bool stacked = false`: Whether the values are always below the names.

## Its pieces

`WeDescription(…)`: A row of a `WeDescriptionList`, with a name and a value.

- `required Widget term`: The name, such as "Order number".
- `required Widget details`: The value.

Used with it: [`WeButton`](button.md), [`WeCard`](card.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        children: [
          WeCard(
            child: WeDescriptionList(
              items: [
                WeDescription(
                  term: const Text('Room'),
                  details: Text(second ? 'Loft' : 'Hall'),
                ),
                WeDescription(
                  term: const Text('Day'),
                  details: Text(second ? 'Friday' : 'Monday'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
