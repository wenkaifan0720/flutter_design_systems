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

- `items`: The rows, in order.
- `stacked`: Whether the values are always below their terms; when null, only in a list narrower than 120 art pixels.

API: [PixelDescriptionList](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label stands at the reading start. Where there is little room, the value can move under it.
