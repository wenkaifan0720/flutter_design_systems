# Disclosure: `MacOs9Disclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`MacOs9Accordion`](accordion.md) for several of them in a row.
- [`MacOs9Popover`](popover.md) for a note that leaves the page as it is.

## How it is made

`MacOs9Disclosure(…)`

- `required Widget label`: The label, usually a `Text`.
- `Object? value`: What stands for it in a `MacOs9Accordion`.
- `bool? isExpanded`: Whether `child` shows; null lets it keep that itself, from `initiallyExpanded` on.
- `bool initiallyExpanded = false`: Whether `child` shows at first, when `isExpanded` is null.
- `ValueChanged<bool>? onChanged`: Called when the user shows or hides `child`.
- `required Widget child`: What it shows and hides.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const MacOs9Disclosure(
        label: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
