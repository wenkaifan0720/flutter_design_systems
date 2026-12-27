# Link in IBM Carbon

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/carbon.md) for something that happens on this screen.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read the guide

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => CarbonLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      CarbonPageRoute<void>(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Borrow a book for up to three weeks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                CarbonLink(
                  Text('Back to library'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `label`: The text (a `Text` takes the body text style in the link's colour).
- `onPressed`: What a press does; null turns it off.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Overrides, over `CarbonThemeData.linkStyle`, for its state: its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the line under it (`RawStyle.side`, else `RawStyle.sideColor`; the text colour unless given), its overlay (`RawStyle.overlayColor`), its padding (`RawStyle.padding`), its target (`RawStyle.tapTargetSize`) and its pointer (`RawStyle.mouseCursor`).

API: [CarbonLink](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
