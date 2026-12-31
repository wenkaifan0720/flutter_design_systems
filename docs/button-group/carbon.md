# Button group in IBM Carbon

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/carbon.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/carbon.md) for one main action and its variants.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Adjust zoom

```dart
import 'package:carbon_ui/carbon_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: CarbonButtonGroup(
          items: [
            CarbonButtonGroupItem(
              label: 'Out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            CarbonButtonGroupItem(
              label: 'In',
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The buttons.
- `iconsOnly`: Whether buttons with an icon show only the icon.
- `style`: Its style, over `CarbonThemeData.buttonGroupStyle` and `CarbonThemeData.buttonStyle`.

API: [CarbonButtonGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems Tab goes from button to button. In the others the group is one Tab stop, and the arrow keys do. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button is at the reading start, on the right in right-to-left text.
