# Description list in Ant Design

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/ant.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/ant.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ant.md) for the one figure that matters most.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Inspect a booking

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDescriptions(
            items: [
              AntDescription(
                label: const Text('Room'),
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              AntDescription(
                label: const Text('Day'),
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The names and values.
- `title`: What it is about, over them.
- `extra`: What stands at the end of the `title`: a button.
- `bordered`: Whether lines part them, with the names on grey.
- `vertical`: Whether a value stands under its name and not beside it.
- `columns`: How many stand in a row; by the room when null: three from 768 on, two from 576, else one.
- `size`: How much room the rows leave.

API: [AntDescriptions](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDescriptions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
