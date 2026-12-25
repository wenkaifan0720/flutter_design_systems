# Disclosure in Comic

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/comic.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/comic.md) for a note that leaves the page as it is.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read pickup instructions

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ComicDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The header and accessible name.
- `child`: Content shown while expanded.
- `initiallyExpanded`: Initial state when uncontrolled.
- `expanded`: A controlled state, or null to maintain state internally.
- `onExpansionChanged`: Reports a requested state change once.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [ComicDisclosure](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
