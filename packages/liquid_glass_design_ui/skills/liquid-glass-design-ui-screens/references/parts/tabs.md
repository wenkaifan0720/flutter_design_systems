# Tabs: `GlassSegmentedControl`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`GlassTabBar`](navigation-bar.md) for the main places of an app.
- [`GlassDisclosure`](accordion.md) for sections people read one below the other.

## How it is made

With the constructors and parameters on the page [Segmented control](segmented-control.md): it is the same component.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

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
```
