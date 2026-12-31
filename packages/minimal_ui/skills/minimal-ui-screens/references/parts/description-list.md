# Description list: `MinimalDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`MinimalTable`](table.md) for the facts of several things.
- [`MinimalFormField`](form-field.md) for values people can change.
- [`MinimalStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`MinimalDescriptionList(…)`

- `required List<MinimalProperty> properties`: The properties.

## Its pieces

`MinimalProperty(…)`: A property in a `MinimalDescriptionList`: an icon, a label and a value.

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? value`: The value; null shows `placeholder`.
- `String? detail`: A note after `value`, such as `best 21d`.
- `bool mono = false`: Whether `value` is in Geist Mono, for a number, an id or a time.
- `MinimalTone? tone`: The colour of a dot before `value`; null for none.
- `Widget? child`: A widget in place of `value`.
- `String? placeholder`: Shown when there is no value; `MinimalLocalizations.empty` when null.
- `String? semanticValue`: What a screen reader reads in place of `value` or `child`.
- `VoidCallback? onPressed`: Called when pressed.
- `List<MinimalMenuItem>? items`: The values to choose from, in a menu.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `onPressed == null || items == null`.

Used with it: [`MinimalButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDescriptionList(
            properties: [
              MinimalProperty(
                icon: Icon(LucideIcons.mapPin),
                label: 'Room',
                value: second ? 'Loft' : 'Hall',
              ),
              MinimalProperty(
                icon: Icon(LucideIcons.calendar),
                label: 'Day',
                value: second ? 'Friday' : 'Monday',
              ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
