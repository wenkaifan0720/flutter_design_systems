# Description list in Mac OS 9

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/mac_os_9.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/mac_os_9.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/mac_os_9.md) for the one figure that matters most.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Inspect a booking

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DescriptionList(
            entries: [
              MacOs9Description(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              MacOs9Description(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `entries`: The lines.

API: [MacOs9DescriptionList](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DescriptionList-class.html)

## Parameters of MacOs9Description

- `label`: What it is about, such as "Kind".
- `value`: What there is to say, usually a `Text`.

API: [MacOs9Description](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Description-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label is at the reading start. Where there is little room, the value can move under it.
