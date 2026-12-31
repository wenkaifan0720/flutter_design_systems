# Disclosure in Civic

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/civic.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/civic.md) for a note that leaves the page as it is.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read pickup instructions

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CivicDetails(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The line, such as "Help with proof of address".
- `child`: The content, shown while it is open.
- `initiallyExpanded`: Whether it is open at first.
- `onExpansionChanged`: Called with whether it is open, when that changes.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `CivicThemeData.detailsStyle`.

API: [CivicDetails](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicDetails-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
