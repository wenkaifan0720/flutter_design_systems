# Description list: `CarbonDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`CarbonTable`](table.md) for the facts of several things.
- [`CarbonTextField`](form-field.md) for values people can change.
- [`CarbonStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`CarbonDescriptionList(…)`

- `required List<CarbonDescription> entries`: The terms with their descriptions.

## Its pieces

`CarbonDescription(term, description)`: A term and its description in a `CarbonDescriptionList`.

- `String term`: The term, such as "Author".
- `String description`: What it is.

Used with it: [`CarbonButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonDescriptionList(
            entries: [
              CarbonDescription('Room', second ? 'Loft' : 'Hall'),
              CarbonDescription('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
