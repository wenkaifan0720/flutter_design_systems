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

- `title`: The heading's words.
- `child`: What it opens to.
- `leading`: A glyph before the title.
- `initiallyExpanded`: Whether it starts open, when it keeps its own state.
- `expanded`: Whether it is open, when the app keeps it; null keeps it here.
- `onExpansionChanged`: Called with whether it is opening.
- `style`: Overrides, over `HologramThemeData.disclosureStyle`.

API: [HologramDisclosure](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
