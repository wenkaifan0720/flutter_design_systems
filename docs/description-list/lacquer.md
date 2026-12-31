# Description list in Art Deco

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/lacquer.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/lacquer.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/lacquer.md) for the one figure that matters most.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Inspect a booking

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerDescriptionList(
            entries: [
              LacquerDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              LacquerDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `entries`: The terms with their details.

API: [LacquerDescriptionList](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label stands at the reading start. Where there is little room, the value can move under it.
