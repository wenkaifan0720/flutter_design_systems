# Link in Sketch

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md) for something that happens on this screen.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Read the guide

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => SketchLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      SketchPageRoute<void>(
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
                SketchLink(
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
  const SketchApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `label`: The text, usually a `Text`.
- `onPressed`: Called when it is pressed; null disables it.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: The style; it overrides `SketchThemeData.linkStyle` and `SketchThemeData.textButtonStyle`.

API: [SketchLink](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter follows it.
- **Screen readers.** It is read as a link. Let its words say where it leads: "here" says nothing.
- **Direction and type.** It follows the reading direction and wraps with the text round it.
