# Disclosure in Brutalism

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/brutal.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/brutal.md) for a note that leaves the page as it is.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Read pickup instructions

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const BrutalDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The heading.
- `child`: What it shows when open.
- `subtitle`: A line under the heading, in the muted colour.
- `expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `initiallyExpanded`: Where its own state starts.
- `onExpansionChanged`: Called with the state a press asks for.
- `style`: Its style, over BrutalThemeData.disclosureStyle.

API: [BrutalDisclosure](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
