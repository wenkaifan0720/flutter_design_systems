# Accordion

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people switch between.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cupertino.md).

## Read delivery questions

```dart
import 'package:appliance_ui/appliance_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: ApplianceAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          ApplianceDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The sections, `ApplianceDisclosure`s each with a `value`, in reading order.
- `multiple`: Whether more than one section may stand open; false here.
- `initiallyExpanded`: The values of the sections open at first.
- `expanded`: The open sections' values, when the caller keeps them.
- `onExpansionChanged`: Called with the open sections' values after a press.
- `collapsible`: Whether the open section may be shut again.

API: [ApplianceAccordion](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
