# Description list: `AntDescriptions`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`AntTable`](table.md) for the facts of several things.
- [`AntInput`](form-field.md) for values people can change.
- [`AntStatistic`](stat-tile.md) for the one figure that matters most.

## How it is made

`AntDescriptions(…)`

- `required List<AntDescription> items`: The names and values.
- `Widget? title`: A title above them.
- `Widget? extra`: A widget at the end of the title, such as a button.
- `bool bordered = false`: Whether it is a table with a border, lines and a grey background behind the names.
- `bool vertical = false`: Whether a value is below its name instead of beside it.
- `int? columns`: How many are in a row; when null, three in a width of 768 or more, two from 576, else one.
- `AntSize size = AntSize.large`: The size; a smaller one has less space between the rows.

## Its pieces

`AntDescription(…)`: A name with its value, in an `AntDescriptions`.

- `required Widget label`: The name.
- `required Widget child`: The value.

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDescriptions(
            items: [
              AntDescription(
                label: const Text('Room'),
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              AntDescription(
                label: const Text('Day'),
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
