# Disclosure in Hologram

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note that leaves the page as it is.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read pickup instructions

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: HologramDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: The content.
- `leading`: An icon before the title.
- `initiallyExpanded`: Whether it is open at first, when `expanded` is null.
- `expanded`: Whether it is open, when the app remembers it; null leaves it to the component.
- `onExpansionChanged`: Called with whether it opens.
- `style`: The style of the heading, over `HologramThemeData.disclosureStyle`, with `WidgetState.selected` while it is open.

API: [HologramDisclosure](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
