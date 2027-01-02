# Disclosure in Mac OS 9

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/mac_os_9.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/mac_os_9.md) for a note that leaves the page as it is.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read pickup instructions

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `label`: The label, usually a `Text`.
- `value`: What stands for it in a `MacOs9Accordion`.
- `isExpanded`: Whether `child` shows; null lets it keep that itself, from `initiallyExpanded` on.
- `initiallyExpanded`: Whether `child` shows at first, when `isExpanded` is null.
- `onChanged`: Called when the user shows or hides `child`.
- `child`: What it shows and hides.

API: [MacOs9Disclosure](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Disclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
