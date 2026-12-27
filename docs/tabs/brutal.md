# Tabs in Brutalism

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/brutal.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/brutal.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/brutal.md) for sections people read one below the other.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Switch sections

```dart
import 'package:brutal_ui/brutal_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrutalTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onTap: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: Tab labels in reading order.
- `selectedIndex`: Index of the visible section.
- `onTap`: Receives the chosen index.
- `expand`: Controls whether tabs share the available width.
- `style`: Overrides the component’s themed appearance.

API: [BrutalTabBar](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
