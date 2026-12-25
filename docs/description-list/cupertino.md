# Description list in Cupertino (Flutter)

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/cupertino.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cupertino.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cupertino.md) for the one figure that matters most.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Inspect a booking

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        children: [
          CupertinoListSection.insetGrouped(
            children: [
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.location),
                title: const Text('Room'),
                additionalInfo: Text(second ? 'Loft' : 'Hall'),
              ),
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.calendar),
                title: const Text('Day'),
                additionalInfo: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          CupertinoButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: InspectBooking())),
  ),
);
```

## Parameters

- `title`: The label.
- `additionalInfo`: The value, set at the end of the row.
- `leading`: An icon before the label.
- `subtitle`: A second line under the label.
- `trailing`: A widget after the value.

API: [CupertinoListTile](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
