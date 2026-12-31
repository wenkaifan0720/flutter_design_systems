# Description list: `PolariscopeDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`PolariscopeTable`](table.md) for the facts of several things.
- [`PolariscopeTextField`](form-field.md) for values people can change.
- [`PolariscopeStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`PolariscopeDescriptionList(…)`

- `required List<PolariscopeDescription> items`: The entries, in order.
- `bool? stacked`: Whether the details are below their terms; when null, only in a narrow space or with large text.
- `int termFlex = 2`: The terms' share of the width, when side by side.
- `int detailsFlex = 3`: The details' share of the width, when side by side.

## Its pieces

`PolariscopeDescription(term, details)`: An entry of a `PolariscopeDescriptionList`.

- `String term`: What is described.
- `Widget details`: The value.

Used with it: [`PolariscopeButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeDescriptionList(
            items: [
              PolariscopeDescription('Room', Text(second ? 'Loft' : 'Hall')),
              PolariscopeDescription('Day', Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
