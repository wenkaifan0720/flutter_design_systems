# Description list: `GlossDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`GlossTable`](table.md) for the facts of several things.
- [`GlossFormField`](form-field.md) for values people can change.
- [`GlossStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`GlossDescriptionList(…)`

- `required List<GlossDescription> entries`: The lines.

## Its pieces

`GlossDescription(term, detail)`: One line of a `GlossDescriptionList`.

- `Widget term`: What is described.
- `Widget detail`: What it is.

Used with it: [`GlossButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossDescriptionList(
            entries: [
              GlossDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              GlossDescription(Text('Day'), Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
