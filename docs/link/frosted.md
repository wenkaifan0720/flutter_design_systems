# Link in Frosted Glass

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/frosted.md) for something that happens on this screen.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read the guide

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => FrostedLink(
    'Reading guide',
    link: 'Reading guide',
    onPressed: () => Navigator.of(context).push<void>(
      FrostedPageRoute<void>(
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
                FrostedLink(
                  'Back to library',
                  link: 'Back to library',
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
  const FrostedApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `text`: Destination name shown to the reader.
- `onPressed`: Opens the guide or returns to the library.

API: [FrostedLink](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
