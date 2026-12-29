# Disclosure in IBM Carbon

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note that leaves the page as it is.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read pickup instructions

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CarbonDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: Its heading (a `Text` takes the label style).
- `child`: What it holds.
- `initiallyOpen`: Whether it starts open.
- `onOpenChanged`: Called as it opens (true) or closes.
- `semanticLabel`: Its heading's name to a screen reader; null: `title`'s text.
- `style`: Overrides, over `CarbonThemeData.disclosureStyle`: the heading's overlay under a pointer or a press (`RawStyle.overlayColor`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its chevron (`RawStyle.iconColor`, `RawStyle.iconSize`), its padding (`RawStyle.padding`) and size, its cursor and the layers under and over it; the line at its foot (`RawStyle.side`, else `RawStyle.sideColor`) and the spring it opens on (`RawStyle.motion`).

API: [CarbonDisclosure](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
