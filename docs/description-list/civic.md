# Description list in Civic

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/civic.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/civic.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/civic.md) for the one figure that matters most.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Inspect a booking

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicSummaryList(
            rows: [
              CivicSummaryRow(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              CivicSummaryRow(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `rows`: The rows, in order.
- `style`: Its style, over `CivicThemeData.summaryListStyle`.

API: [CivicSummaryList](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSummaryList-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label stands at the reading start. Where there is little room, the value can move under it.
