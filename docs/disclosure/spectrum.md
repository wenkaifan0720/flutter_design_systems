# Disclosure in Adobe Spectrum

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/spectrum.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md) for a note that leaves the page as it is.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read pickup instructions

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: SpectrumDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: The content.
- `trailing`: A button at the end of the title, which has its own press.
- `value`: The value it stands for in the `SpectrumAccordion.expanded` of its group.
- `expanded`: Whether it is open; when null, it keeps this itself.
- `initiallyExpanded`: Whether it is open at first, when `expanded` is null.
- `onExpansionChanged`: Called with the new value when the title is pressed.
- `enabled`: Whether it can be opened and closed.
- `maintainState`: Whether `child` keeps its state while it is hidden.
- `headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.
- `quiet`: Whether it has no lines above and below; when null, as in its accordion.
- `density`: The height of the title; when null, that of its accordion.

API: [SpectrumDisclosure](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
