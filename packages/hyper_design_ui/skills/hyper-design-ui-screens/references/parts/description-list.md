# Description list: `HyperDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`HyperTable`](table.md) for the facts of several things.
- [`HyperTextField`](form-field.md) for values people can change.
- [`HyperStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`HyperDescriptionList(…)`

- `required List<HyperDescription> items`: The lines in their order.
- `bool stacked = false`: Whether the value is always below its name.

## Its pieces

`HyperDescription(…)`: A name and what belongs to it, in a `HyperDescriptionList`.

- `required Widget term`: The name, such as "Seat".
- `required Widget details`: What belongs to it, such as "14A".

Used with it: [`HyperButton`](button.md), [`HyperCard`](card.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperCard(
            child: HyperDescriptionList(
              items: [
                HyperDescription(
                  term: const Text('Room'),
                  details: Text(second ? 'Loft' : 'Hall'),
                ),
                HyperDescription(
                  term: const Text('Day'),
                  details: Text(second ? 'Friday' : 'Monday'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
