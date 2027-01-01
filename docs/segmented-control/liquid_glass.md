# Segmented control in Liquid Glass

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/liquid_glass.md) for options that can be on together.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a reporting period

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});

  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<String>(
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
          children: const {'Week': Text('Week'), 'Month': Text('Month')},
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Give a segment a menu

The menu is there with a Mac’s sizes alone, and a small arrow after the words says so. With the keyboard on the segment the down arrow opens it. On a phone and a tablet put its commands in another place.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OrderFiles extends StatefulWidget {
  const OrderFiles({super.key});

  @override
  State<OrderFiles> createState() => _OrderFilesState();
}

class _OrderFilesState extends State<OrderFiles> {
  String view = 'List', order = 'name';

  // Only with a Mac's sizes has a segment a menu.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<String>(
          semanticLabel: 'View',
          value: view,
          onChanged: (next) => setState(() => view = next),
          tooltips: const {
            'Icons': 'Show the files as icons',
            'List': 'Show the files in a list',
          },
          menus: {
            'List': [
              for (final by in ['name', 'date', 'size'])
                GlassMenuItem(
                  label: 'By $by',
                  checked: order == by,
                  onPressed: () => setState(() {
                    view = 'List';
                    order = by;
                  }),
                ),
            ],
          },
          children: const {'Icons': Text('Icons'), 'List': Text('List')},
        ),
        const SizedBox(height: 12),
        Text(view == 'List' ? 'List by $order' : 'Icons'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: OrderFiles()),
  ),
);
```

## Parameters

- `value`: The chosen segment, a key of `children`.
- `onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `color`: The colour under the chosen segment.
- `trackColor`: The colour of the track.
- `semanticLabel`: The name for a screen reader.
- `tabs`: Whether it changes what the page shows, such as its sections, rather than set a value.
- `disabledChildren`: The keys of the `children` nobody can choose now.
- `tooltips`: What each of the `children` is for, in a few words, by its key: it comes as a pointer rests on it, as a `GlassTooltip`, and a screen reader hears it.
- `menus`: The rows of a menu that one of the `children` has besides what it stands for, by its key, such as the kinds of a list.

API: [GlassSegmentedControl](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
