# Tabs in Liquid Glass

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/liquid_glass.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md) for sections people read one below the other.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Switch sections

iOS shows the sections of a page with a segmented control. `GlassTabBar.strip` has the tabs of the app along the top of an iPad.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});

  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  // A page's own sections are a segmented control on iOS; the tab bar is for the app's places.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<int>(
          semanticLabel: 'Draft sections',
          tabs: true,
          value: selected,
          onChanged: (index) => setState(() => selected = index),
          children: const {0: Text('Overview'), 1: Text('Activity')},
        ),
        const SizedBox(height: 16),
        Text(selected == 0 ? 'Private draft' : 'Created today'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `value`: The chosen segment, a key of `children`.
- `onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `semanticLabel`: The name for a screen reader.
- `tabs`: Whether it changes what the page shows, such as its sections, rather than set a value.

API: [GlassSegmentedControl](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
