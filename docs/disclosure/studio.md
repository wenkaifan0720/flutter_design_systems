# Disclosure in Studio

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/studio.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md) for a note that leaves the page as it is.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Read pickup instructions

```dart
import 'package:studio_ui/studio_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const StudioDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: What it is about.
- `child`: What it shows open.
- `initiallyExpanded`: Whether it starts open.
- `onExpansionChanged`: Called as it opens or closes.

API: [StudioDisclosure](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
