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
- `title`: A title above them.
- `extra`: A widget at the end of the title, such as a button.
- `bordered`: Whether it is a table with a border, lines and a grey background behind the names.
- `vertical`: Whether a value is below its name instead of beside it.
- `columns`: How many are in a row; when null, three in a width of 768 or more, two from 576, else one.
- `size`: The size; a smaller one has less space between the rows.

API: [AntDescriptions](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDescriptions-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label stands at the reading start. Where there is little room, the value can move under it.
