# Description list in Studio

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/studio.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/studio.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/studio.md) for the one figure that matters most.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Inspect a booking

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioDescriptionList(
            entries: [
              StudioDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              StudioDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `entries`: The pairs, in order.

API: [StudioDescriptionList](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
