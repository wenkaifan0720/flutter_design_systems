# Chips

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for labels chosen from a long list.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/cupertino.md).

## Filter saved items

Put several in a `Wrap`. On a phone a chosen one has a tick in its corner.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntCheckableTag(
        checked: savedOnly,
        onChanged: (next) => setState(() => savedOnly = next),
        child: const Text('Saved'),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `checked`: Whether it is on.
- `onChanged`: Called with whether it is on; null turns it off for good.
- `child`: The word.
- `icon`: An icon before the word.
- `semanticLabel`: What a screen reader says in place of the word.

API: [AntCheckableTag](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCheckableTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
