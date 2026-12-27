# Section header

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider.md) for a break that needs no name.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cupertino.md).

## Browse the agenda

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `text`: Supplies the displayed text.
- `trailing`: What sits at its end.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceSectionHeader](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
