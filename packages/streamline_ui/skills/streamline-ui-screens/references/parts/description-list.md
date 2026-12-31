# Description list: `StreamlineDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`StreamlineTable`](table.md) for the facts of several things.
- [`StreamlineTextField`](form-field.md) for values people can change.
- [`StreamlineStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`StreamlineDescriptionList(…)`

- `required List<StreamlineDescription> items`: The lines.
- `bool? stacked`: Whether the details stand below their name; null does so in less than 360 width and with large text.
- `int termFlex = 2`: The names' share of the width, when side by side.
- `int detailsFlex = 3`: The details' share of the width, when side by side.

## Its pieces

`StreamlineDescription(term, details)`: One line of a `StreamlineDescriptionList`.

- `String term`: The name of the line, as "Departs".
- `Widget details`: What it says, usually a `Text`.

Used with it: [`StreamlineButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineDescriptionList(
            items: [
              StreamlineDescription('Room', Text(second ? 'Loft' : 'Hall')),
              StreamlineDescription('Day', Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
