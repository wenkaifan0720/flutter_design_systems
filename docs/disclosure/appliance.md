# Disclosure in Appliance

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/appliance.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/appliance.md) for a note that leaves the page as it is.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Read pickup instructions

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ApplianceDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title of the row.
- `child`: What shows when it is open.
- `subtitle`: A second line under the title.
- `open`: Whether it is open; null keeps the state inside.
- `onChanged`: Called with true when it opens and false when it closes.
- `initiallyOpen`: Whether it is open at first, when `open` is null.
- `style`: The style of the row, over `ApplianceThemeData.listTileStyle`.

API: [ApplianceDisclosure](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
