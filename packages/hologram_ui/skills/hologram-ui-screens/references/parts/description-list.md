# Description list: `HologramDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`HologramTable`](table.md) for the facts of several things.
- [`HologramField`](form-field.md) for values people can change.
- [`HologramStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`HologramDescriptionList(…)`

- `required List<HologramDescription> items`: The names and values.
- `bool? stacked`: Whether the values are below the names; null decides by the width.
- `int termFlex = 2`: How much of a line the name takes, compared with `detailsFlex`.
- `int detailsFlex = 3`: How much of a line the value takes, compared with `termFlex`.

## Its pieces

`HologramDescription(term, details)`: A name and its value, for a `HologramDescriptionList`.

- `String term`: The name, such as "Status".
- `Widget details`: The value.

Used with it: [`HologramButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDescriptionList(
            items: [
              HologramDescription('Room', Text(second ? 'Loft' : 'Hall')),
              HologramDescription('Day', Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
