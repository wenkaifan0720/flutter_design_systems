# Accordion

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people switch between.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cupertino.md).

## Read delivery questions

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: SingleChildScrollView(
      child: AntCollapse<String>(
        accordion: true,
        initiallyExpanded: const {'Delivery times'},
        panels: [
          for (final (title, answer) in _questions)
            AntCollapsePanel(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `panels`: The panels.
- `expanded`: The open ones; its own state when null.
- `initiallyExpanded`: The ones open at first, where `expanded` is null.
- `onExpansionChanged`: Called with the ones that are to be open.
- `accordion`: Whether one closes when another opens.
- `bordered`: Whether a line is round it and each open panel is white.
- `ghost`: Whether it has no ground and no lines at all.
- `arrowAtEnd`: Whether the arrow stands at the title's end; on a phone it always does.
- `size`: How large it is on a computer.

API: [AntCollapse](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCollapse-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
