# Disclosure in Ant Design

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/ant.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ant.md) for a note that leaves the page as it is.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read pickup instructions

This is an `AntCollapse` with one panel. `ghost` takes its ground and its lines away.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: AntCollapse<String>(
        ghost: true,
        panels: [
          AntCollapsePanel(
            value: 'pickup',
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `panels`: The panels.
- `ghost`: Whether it has no ground and no lines at all.
- `arrowAtEnd`: Whether the arrow stands at the title's end; on a phone it always does.
- `expanded`: The open ones; its own state when null.
- `onExpansionChanged`: Called with the ones that are to be open.

API: [AntCollapse](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCollapse-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
