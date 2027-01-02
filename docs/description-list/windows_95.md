# Description list in Windows 95

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/windows_95.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/windows_95.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/windows_95.md) for the one figure that matters most.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Inspect a booking

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95DescriptionList(
            entries: [
              Win95Description(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              Win95Description(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `entries`: The lines.

API: [Win95DescriptionList](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95DescriptionList-class.html)

## Parameters of Win95Description

- `label`: What it is about, such as "Kind".
- `value`: What there is to say, usually a `Text`.

API: [Win95Description](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Description-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label is at the reading start. Where there is little room, the value can move under it.
