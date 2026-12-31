# Description list: `PixelDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`PixelTable`](table.md) for the facts of several things.
- [`PixelTextField`](form-field.md) for values people can change.
- [`PixelStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`PixelDescriptionList(…)`

- `required List<PixelDescription> items`: The rows, in order.
- `bool? stacked`: Whether the values are always below their terms; when null, only in a list narrower than 120 art pixels.
- `int termFlex = 2`: The names' share of the width, when side by side.
- `int detailsFlex = 3`: The details' share of the width, when side by side.

## Its pieces

`PixelDescription(term, details)`: A row of a `PixelDescriptionList`: a term and its value.

- `String term`: The term, such as "Status".
- `Widget details`: The value, such as a `Text`.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelDescriptionList(
            items: [
              PixelDescription('Room', Text(second ? 'Loft' : 'Hall')),
              PixelDescription('Day', Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```
