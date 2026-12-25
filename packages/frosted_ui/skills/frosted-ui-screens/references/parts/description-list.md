# Description list: `FrostedDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`FrostedTable`](table.md) for the facts of several things.
- [`FrostedTextField`](form-field.md) for values people can change.
- [`FrostedStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`FrostedDescriptionList(…)`

- `required List<FrostedKeyValue> children`: The child widgets in reading order.
- `bool grid = false`: Controls how the label–value pairs are laid out.

## Its pieces

`FrostedKeyValue(…)`

- `required Widget label`: What the fact is.
- `Widget? value`: The fact itself: at the end, or under the label where it has no room beside it.
- `Widget? valueWidget`: Draws the value in place of `value`'s words: at the end, or under the label where it has no room beside it.
- `Widget? subtitle`: A quiet line under the value.
- `VoidCallback? onPressed`: What a press does; null leaves the fact still.
- `Widget? trailing`: What stands after the value.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`FrostedButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedDescriptionList(
            children: [
              FrostedKeyValue(
                label: Text('Room'),
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              FrostedKeyValue(
                label: Text('Day'),
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
