# Description list: `StudioDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`StudioTable`](table.md) for the facts of several things.
- [`StudioFormField`](form-field.md) for values people can change.
- [`StudioStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`StudioDescriptionList(…)`

- `required List<StudioDescription> entries`: The terms and values, in order.

## Its pieces

`StudioDescription(term, detail)`: A term with its value in a `StudioDescriptionList`.

- `Widget term`: The term.
- `Widget detail`: Its value.

Used with it: [`StudioButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioDescriptionList(
            entries: [
              StudioDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              StudioDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
