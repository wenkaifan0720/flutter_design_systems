# Description list in Hologram

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hologram.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hologram.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hologram.md) for the one figure that matters most.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Inspect a booking

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDescriptionList(
            items: [
              HologramDescription('Room', Text(second ? 'Loft' : 'Hall')),
              HologramDescription('Day', Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The pairs: `HologramDescription`s, each a term and its details.
- `stacked`: Whether each term stands over its details; null decides by width.
- `termFlex`: The term's share of a line, beside its details.
- `detailsFlex`: The details' share of a line.
- `style`: Overrides, over `HologramThemeData.descriptionListStyle`.

API: [HologramDescriptionList](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
