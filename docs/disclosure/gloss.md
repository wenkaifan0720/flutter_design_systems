# Disclosure in Gloss

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/gloss.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/gloss.md) for a note that leaves the page as it is.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Read pickup instructions

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const GlossDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: What it is about.
- `child`: What it opens to.
- `subtitle`: A line under the title.
- `expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `initiallyExpanded`: Whether it starts open, when it holds its own.
- `onExpansionChanged`: Called with whether it is now open.
- `style`: Its own style, over GlossThemeData.disclosureStyle.

API: [GlossDisclosure](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
