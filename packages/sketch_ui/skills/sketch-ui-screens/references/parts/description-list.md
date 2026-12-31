# Description list: `SketchDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`SketchTable`](table.md) for the facts of several things.
- [`SketchTextField`](form-field.md) for values people can change.
- [`SketchStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`SketchDescriptionList(…)`

- `required List<SketchDescription> entries`: The terms and values, in order.

## Its pieces

`SketchDescription(term, description)`: A term with its value in a `SketchDescriptionList`.

- `String term`: The term.
- `String description`: What it is.

Used with it: [`SketchButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchDescriptionList(
            entries: [
              SketchDescription('Room', second ? 'Loft' : 'Hall'),
              SketchDescription('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
