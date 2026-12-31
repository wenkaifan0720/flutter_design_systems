# Description list: `FrostedDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`FrostedTable`](table.md) for the facts of several things.
- [`FrostedTextField`](form-field.md) for values people can change.
- [`FrostedStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`FrostedDescriptionList(…)`

- `required List<FrostedKeyValue> children`: The rows.
- `bool grid = false`: Whether there are three side by side on a desktop.

## Its pieces

`FrostedKeyValue(…)`: A `label` with its `value` in a `FrostedDescriptionList`, and perhaps a `subtitle` below the value.

- `required Widget label`: The label.
- `Widget? value`: The value, at the end or below the label.
- `Widget? valueWidget`: A widget instead of `value`.
- `Widget? subtitle`: The text below the value.
- `VoidCallback? onPressed`: Called when it is pressed; null for no action.
- `Widget? trailing`: What is after the value.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `value != null || valueWidget != null`.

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
