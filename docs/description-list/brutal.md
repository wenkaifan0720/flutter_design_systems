# Description list in Brutalism

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/brutal.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/brutal.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/brutal.md) for the one figure that matters most.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Inspect a booking

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalDescriptionList(
            entries: [
              BrutalDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              BrutalDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `entries`: The terms, top to bottom.
- `style`: Its style, over BrutalThemeData.descriptionListStyle.

API: [BrutalDescriptionList](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
