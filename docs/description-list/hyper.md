# Description list in HyperOS

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hyper.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hyper.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md) for the one figure that matters most.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Inspect a booking

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperCard(
            child: HyperDescriptionList(
              items: [
                HyperDescription(
                  term: const Text('Room'),
                  details: Text(second ? 'Loft' : 'Hall'),
                ),
                HyperDescription(
                  term: const Text('Day'),
                  details: Text(second ? 'Friday' : 'Monday'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The names and their values.
- `stacked`: Whether each value goes below its name. By default it does on a narrow width and with large text.
- `style`: The text style of the values and the padding of a line.

API: [HyperDescriptionList](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
