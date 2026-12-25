# Link in Streamline

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/streamline.md) for something that happens on this screen.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read the guide

Words in the accent; the lamp behind them lights under the pointer and the keyboard focus.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => StreamlineLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      StreamlinePageRoute<void>(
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
                StreamlineLink(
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
  const StreamlineApp(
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

API: [StreamlineLink](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
