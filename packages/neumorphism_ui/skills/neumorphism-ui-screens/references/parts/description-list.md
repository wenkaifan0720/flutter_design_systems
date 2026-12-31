# Description list: `NeumorphicDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`NeumorphicTable`](table.md) for the facts of several things.
- [`NeumorphicFormField`](form-field.md) for values people can change.
- [`NeumorphicStatTile`](stat-tile.md) for the one figure that matters most.

## How it is made

`NeumorphicDescriptionList(items, …)`

- `List<NeumorphicDescription> items`: The terms with their values, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NeumorphicDescription(…)`: A term with its value in a `NeumorphicDescriptionList`.

- `required Widget term`: The term.
- `required Widget details`: The value, usually a `Text`.
- `bool live = false`: Whether the value is for something that is on, so that it has the accent colour.

Used with it: [`NeumorphicButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicDescriptionList([
            NeumorphicDescription(
              term: Text('Room'),
              details: Text(second ? 'Loft' : 'Hall'),
            ),
            NeumorphicDescription(
              term: Text('Day'),
              details: Text(second ? 'Friday' : 'Monday'),
            ),
          ]),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
