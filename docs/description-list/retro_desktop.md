# Description list in Retro Desktop

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/retro_desktop.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/retro_desktop.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md) for the one figure that matters most.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Inspect a booking

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopDescriptionList([
              RetroDesktopFact('Room', second ? 'Loft' : 'Hall'),
              RetroDesktopFact('Day', second ? 'Friday' : 'Monday'),
            ]),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(second ? 'First booking' : 'Second booking'),
              onPressed: () => setState(() => second = !second),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `facts`: The labelled facts displayed in order.
- `leaders`: Whether dotted leaders connect labels and values.

API: [RetroDesktopDescriptionList](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
