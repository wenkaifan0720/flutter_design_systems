# Link in Mac OS 9

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/mac_os_9.md) for something that happens on this screen.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read the guide

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Link(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      MacOs9PageRoute<void>(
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
                MacOs9Link(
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
  const MacOs9App(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called with a press.
- `child`: The text, usually a `Text`.
- `semanticLabel`: What screen readers say instead of the text.

API: [MacOs9Link](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Link-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter follows it.
- **Screen readers.** It is read as a link. Let its words say where it leads: "here" says nothing.
- **Direction and type.** It follows the reading direction and wraps with the text round it.
