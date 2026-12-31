# Description list: `GlassDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`GlassTable`](table.md) for the facts of several things.
- [`GlassTextField`](form-field.md) for values people can change.
- [`GlassStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`GlassDescriptionList(…)`

- `required List<GlassDescription> items`: The terms and their details, in order.
- `Widget? header`: A short title above the card, in semibold grey; a screen reader hears it as a heading.
- `Widget? footer`: Words under the card, in small grey.
- `EdgeInsetsGeometry? margin`: The room beside the card, as a `GlassListSection`'s.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassDescription(…)`: One term of a `GlassDescriptionList` and what is said of it.

- `required Widget term`: What is described ("Length").
- `required Widget detail`: What it is ("5.8 km").

Used with it: [`GlassButton`](button.md), [`GlassList`](app-and-page.md), [`GlassListSection`](grouped-list.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassDescriptionList(
                items: [
                  GlassDescription(
                    term: const Text('Room'),
                    detail: Text(second ? 'Loft' : 'Hall'),
                  ),
                  GlassDescription(
                    term: const Text('Day'),
                    detail: Text(second ? 'Friday' : 'Monday'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => second = !second),
                  child: Text(second ? 'First booking' : 'Second booking'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
