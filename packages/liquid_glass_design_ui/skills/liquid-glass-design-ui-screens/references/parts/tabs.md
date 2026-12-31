# Tabs: `GlassSegmentedControl`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`GlassTabBar`](navigation-bar.md) for the main places of an app.
- [`GlassDisclosure`](accordion.md) for sections people read one below the other.

## How it is made

`GlassSegmentedControl<T>(…)`

- `required T value`: The chosen segment, a key of `children`.
- `required ValueChanged<T>? onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `required Map<T, Widget> children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `Color? color`: What the chosen one lies on.
- `Color? trackColor`: The trough.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.
- `bool tabs = false`: Whether it changes what the page shows, such as its sections, rather than set a value.
- `Set<T> disabledChildren = const {}`: The keys of the `children` nobody can choose now.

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
