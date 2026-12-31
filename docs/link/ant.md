# Link in Ant Design

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ant.md) for something that happens on this screen.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read the guide

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => AntLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      AntPageRoute<void>(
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
                AntLink(
                  child: const Text('Back to library'),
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
  const AntApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called when pressed; null disables it.
- `child`: The text.
- `danger`: Whether it leads to something destructive, such as deleting.
- `semanticLabel`: The name for a screen reader; the text when null.

API: [AntLink](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter follows it.
- **Screen readers.** It is read as a link. Let its words say where it leads: "here" says nothing.
- **Direction and type.** It follows the reading direction and wraps with the text round it.
