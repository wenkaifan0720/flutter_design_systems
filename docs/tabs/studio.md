# Tabs in Studio

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/studio.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/studio.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/studio.md) for sections people read one below the other.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Switch sections

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: Ordered list of tab labels.
- `selectedIndex`: Index of the current section.
- `onChanged`: Receives the chosen index.
- `style`: Overrides the tab bar’s themed finish.

API: [StudioTabBar](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
