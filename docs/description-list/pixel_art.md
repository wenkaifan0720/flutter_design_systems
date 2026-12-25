# Description list in Pixel

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/pixel_art.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/pixel_art.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md) for the one figure that matters most.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Inspect a booking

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

void main() => runApp(
  const PixelApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The pairs: a name and what it comes to.
- `stacked`: Whether each name stands over its value; by the width when null.

API: [PixelDescriptionList](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
