# Disclosure in Minimal

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/minimal.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/minimal.md) for a note that leaves the page as it is.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read pickup instructions

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const MinimalDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: What it holds.
- `child`: What opens under the row.
- `subtitle`: A line under the title.
- `icon`: An icon before the title.
- `initiallyExpanded`: Open on first build, when the page does not hold the state.
- `expanded`: The open state, when the page holds it.
- `onExpansionChanged`: Receives the new expanded state.
- `padding`: The air around child under the row.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [MinimalDisclosure](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
