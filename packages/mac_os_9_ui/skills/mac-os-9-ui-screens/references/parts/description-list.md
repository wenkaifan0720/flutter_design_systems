# Description list: `MacOs9DescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`MacOs9Table`](table.md) for the facts of several things.
- [`MacOs9TextField`](form-field.md) for values people can change.
- [`MacOs9Stat`](stat-tile.md) for the one figure that matters most.

## How it is made

`MacOs9DescriptionList(…)`

- `required List<MacOs9Description> entries`: The lines.

## Its pieces

`MacOs9Description(…)`: One line of a `MacOs9DescriptionList`.

- `required String label`: What it is about, such as "Kind".
- `required Widget value`: What there is to say, usually a `Text`.

Used with it: [`MacOs9Button`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DescriptionList(
            entries: [
              MacOs9Description(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              MacOs9Description(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
