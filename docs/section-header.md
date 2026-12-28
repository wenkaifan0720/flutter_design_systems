# Section header

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider.md) for a break that needs no name.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cupertino.md).

## Browse the agenda

A line with the name of what follows it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntDivider(
            align: AntDividerAlign.start,
            child: Text(tomorrow ? 'Tomorrow' : 'Today'),
          ),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `child`: The words in it.
- `align`: Where `child` stands.
- `plain`: Whether `child` looks like running text and not like a heading.
- `dashed`: Whether the line is dashed.

API: [AntDivider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
