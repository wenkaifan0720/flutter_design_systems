# Description list: `CyberdeckDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`CyberdeckTable`](table.md) for the facts of several things.
- [`CyberdeckFormField`](form-field.md) for values people can change.
- [`CyberdeckStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`CyberdeckDescriptionList(…)`

- `required List<CyberdeckDescriptionEntry> entries`: The lines in their order.

## Its pieces

`CyberdeckDescriptionEntry(…)`: A name and its value in a `CyberdeckDescriptionList`.

- `required Widget term`: The name.
- `required Widget value`: The value.

Used with it: [`CyberdeckButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckDescriptionList(
            entries: [
              CyberdeckDescriptionEntry(
                term: Text('Room'),
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              CyberdeckDescriptionEntry(
                term: Text('Day'),
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
