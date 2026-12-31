# Description list: `ClayDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`ClayTable`](table.md) for the facts of several things.
- [`ClayFormField`](form-field.md) for values people can change.
- [`ClayStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`ClayDescriptionList(…)`

- `required List<ClayDescription> entries`: The terms and values, in order.

## Its pieces

`ClayDescription(term, description)`: A term with its value in a `ClayDescriptionList`.

- `Widget term`: The term.
- `Widget description`: The value, usually a `Text`.

Used with it: [`ClayButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayDescriptionList(
            entries: [
              ClayDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              ClayDescription(Text('Day'), Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
