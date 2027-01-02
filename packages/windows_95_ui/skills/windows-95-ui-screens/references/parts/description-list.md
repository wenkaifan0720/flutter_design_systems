# Description list: `Win95DescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`Win95Table`](table.md) for the facts of several things.
- [`Win95TextField`](form-field.md) for values people can change.
- [`Win95Stat`](stat-tile.md) for the one figure that matters most.

## How it is made

`Win95DescriptionList(…)`

- `required List<Win95Description> entries`: The lines.

## Its pieces

`Win95Description(…)`: One line of a `Win95DescriptionList`.

- `required String label`: What it is about, such as "Kind".
- `required Widget value`: What there is to say, usually a `Text`.

Used with it: [`Win95Button`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95DescriptionList(
            entries: [
              Win95Description(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              Win95Description(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
