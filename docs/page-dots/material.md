# Page indicator dots in Material (Flutter)

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material.md) for steps that have names.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Browse three pages

```dart
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

class BrowsePages extends StatelessWidget {
  const BrowsePages({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 64,
            // Pages also follow a mouse drag, as they follow a finger.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: const TabBarView(
                children: [
                  Center(child: Text('Cover')),
                  Center(child: Text('Notes')),
                  Center(child: Text('Credits')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const TabPageSelector(),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: BrowsePages())),
  ),
);
```

## Parameters

- `controller`: The TabController it follows; DefaultTabController provides one.
- `indicatorSize`: The diameter of each dot.
- `color`: The fill of the other dots.
- `selectedColor`: The fill of the current dot.
- `borderStyle`: Whether the dots have an outline.

API: [TabPageSelector](https://pub.dev/documentation/material_ui/latest/material_ui/TabPageSelector-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
