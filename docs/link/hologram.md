# Link in Hologram

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md) for something that happens on this screen.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read the guide

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => HologramLink(
    const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      HologramPageRoute<void>(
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
                HologramLink(
                  const Text('Back to library'),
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
  const HologramApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `child`: The words.
- `onPressed`: Called on a tap or Enter; null turns the link off.
- `semanticLabel`: What a screen reader says in place of the words.
- `style`: Overrides, over `HologramThemeData.linkStyle`.

API: [HologramLink](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
