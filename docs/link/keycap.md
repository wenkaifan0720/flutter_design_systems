# Link in Keycap

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/keycap.md) for something that happens on this screen.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Read the guide

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => KeycapLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      KeycapPageRoute<void>(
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
                KeycapLink(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to library'),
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
  const KeycapApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Follows the link; null turns it off.
- `child`: The text: usually a `Text`.

API: [KeycapLink](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
