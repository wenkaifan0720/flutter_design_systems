# Disclosure in Streamline

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/streamline.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/streamline.md) for a note that leaves the page as it is.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read pickup instructions

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: StreamlineDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title, which is always shown.
- `child`: The content shown while it is open.
- `leading`: An icon before the title.
- `trailing`: A short note before the arrow, as a count or a total.
- `value`: What stands for it in a `StreamlineAccordion`.
- `expanded`: Whether it is open; null keeps this inside.
- `initiallyExpanded`: Whether it is open at first, when `expanded` is null.
- `onExpansionChanged`: Called when it opens or closes.
- `enabled`: Whether it can be opened and closed.
- `maintainState`: Whether `child` stays built while it is closed.

API: [StreamlineDisclosure](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
