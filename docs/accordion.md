# Accordion

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people switch between.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cupertino.md).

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
- `expanded`: The values of the open ones; when null, it keeps them itself.
- `initiallyExpanded`: The values of those that are open at first, when `expanded` is null.
- `onExpansionChanged`: Called with the values that should be open when a title is pressed.
- `accordion`: Whether opening one closes the others.
- `bordered`: Whether it has a border, and a white background behind open content.
- `ghost`: Whether it has no background and no lines.
- `arrowAtEnd`: Whether the arrow is at the end of the title, as it always is on a phone.
- `size`: The size on a desktop.

API: [AntCollapse](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCollapse-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
