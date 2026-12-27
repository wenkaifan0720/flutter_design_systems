# Link in Backlit

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/backlit.md) for something that happens on this screen.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Read the guide

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => BacklitLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      BacklitPageRoute<void>(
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
                BacklitLink(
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
  const BacklitApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: What a press does; null turns it off.
- `child`: The words, usually a `Text`.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes focus when it appears.
- `semanticLabel`: What a screen reader hears in place of the words.

API: [BacklitLink](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
