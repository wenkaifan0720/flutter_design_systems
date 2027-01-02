# Disclosure in Windows 95

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/windows_95.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/windows_95.md) for a note that leaves the page as it is.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read pickup instructions

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Win95Disclosure(
        label: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `label`: The label, usually a `Text`.
- `value`: What stands for it in a `Win95Accordion`.
- `isExpanded`: Whether `child` shows; null lets it keep that itself, from `initiallyExpanded` on.
- `initiallyExpanded`: Whether `child` shows at first, when `isExpanded` is null.
- `onChanged`: Called when the user shows or hides `child`.
- `child`: What it shows and hides.

API: [Win95Disclosure](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Disclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
