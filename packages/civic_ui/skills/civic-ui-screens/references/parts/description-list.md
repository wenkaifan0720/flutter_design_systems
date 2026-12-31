# Description list: `CivicSummaryList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`CivicTable`](table.md) for the facts of several things.
- [`CivicTextField`](form-field.md) for values people can change.
- [`CivicKeyFigure`](stat-tile.md) for the one figure that matters most.

## How it is made

`CivicSummaryList(…)`

- `required List<CivicSummaryRow> rows`: The rows, in order.

## Its pieces

`CivicSummaryRow(…)`: A row of a `CivicSummaryList`.

- `required String label`: The label, such as "Date of birth".
- `required Widget value`: The value.
- `String? actionLabel`: The label of the link, such as "Change".
- `String? actionSemanticLabel`: The name of the link for a screen reader, such as "Change your name"; `actionLabel` and `label` when null.
- `VoidCallback? onActionPressed`: Called when the link is pressed.
- `Uri? actionUrl`: The address of the page to change it, for the browser and a screen reader.

Used with it: [`CivicButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicSummaryList(
            rows: [
              CivicSummaryRow(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              CivicSummaryRow(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
