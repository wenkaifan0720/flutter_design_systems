# Table

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for items with one or two facts.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/cupertino.md).

## Compare costs

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntTable(
            semanticLabel: 'Costs',
            columns: const [
              AntTableColumn(title: Text('Item')),
              AntTableColumn(title: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `rows`: The rows.
- `size`: The size of the cells.
- `bordered`: Whether there are lines between the columns and around the table.
- `semanticLabel`: The name for a screen reader.

API: [AntTable](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column is at the reading start. With larger text its words wrap, or the table scrolls sideways.
