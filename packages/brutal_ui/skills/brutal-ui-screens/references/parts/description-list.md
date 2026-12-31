# Description list: `BrutalDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`BrutalTable`](table.md) for the facts of several things.
- [`BrutalFormField`](form-field.md) for values people can change.
- [`BrutalStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`BrutalDescriptionList(…)`

- `required List<BrutalDescription> entries`: The terms, from the top.

## Its pieces

`BrutalDescription(term, detail)`: A term in a `BrutalDescriptionList` with its value.

- `Widget term`: The term, in the colour of secondary text.
- `Widget detail`: The value.

Used with it: [`BrutalButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalDescriptionList(
            entries: [
              BrutalDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              BrutalDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
