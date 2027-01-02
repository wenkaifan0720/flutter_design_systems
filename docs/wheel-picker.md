# Wheel picker

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker.md) for a time of day.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/cupertino.md).

## Choose a day with a wheel

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  static const days = [10, 11, 12, 13, 14];
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntPicker(
            semanticLabel: 'Day in November',
            columns: [
              AntPickerColumn(
                itemCount: days.length,
                itemLabel: (i) => '${days[i]}',
                semanticLabel: 'Day',
              ),
            ],
            selection: [days.indexOf(day)],
            onChanged: (next) => setState(() => day = days[next.first]),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `selection`: The index of the selected row in each column.
- `onChanged`: Called with the new selection when a column stops; null disables it.
- `visibleItemCount`: How many rows are visible.
- `semanticLabel`: The name for a screen reader.

API: [AntPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPicker-class.html)

## Parameters of showAntPicker

- `context`: A context inside the app, below its navigator.
- `columns`: The columns to choose from.
- `selection`: The row that is selected in each column at first.
- `title`: The title, between Cancel and OK.

API: [showAntPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntPicker.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
